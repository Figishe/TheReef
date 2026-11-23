from __future__ import annotations

from dataclasses import dataclass
import math
import os
from pathlib import Path
import stat
import tempfile
from typing import Literal

import numpy as np
import soundfile as sf

from model.vo_wav import inspect_wav, with_metadata


@dataclass(frozen=True)
class SilenceTrimConfig:
    """Parameters for detecting and removing silence before speech."""

    mode: Literal["sample", "rms"] = "sample"
    sample_threshold: int = 4
    threshold_dbfs: float = -45.0
    window_ms: float = 10.0
    min_speech_ms: float = 20.0
    keep_ms: float = 20.0
    min_trim_ms: float = 10.0

    def __post_init__(self) -> None:
        if self.mode not in ("sample", "rms"):
            raise ValueError("mode must be 'sample' or 'rms'")
        if self.sample_threshold < 0:
            raise ValueError("sample_threshold must not be negative")
        if self.threshold_dbfs >= 0:
            raise ValueError("threshold_dbfs must be below 0")
        for name in ("window_ms", "min_speech_ms"):
            if getattr(self, name) <= 0:
                raise ValueError(f"{name} must be greater than 0")
        for name in ("keep_ms", "min_trim_ms"):
            if getattr(self, name) < 0:
                raise ValueError(f"{name} must not be negative")


@dataclass(frozen=True)
class SilenceTrimResult:
    original_frames: int
    output_frames: int
    sample_rate: int
    speech_found: bool
    speech_start_frame: int | None
    removed_frames: int

    @property
    def changed(self) -> bool:
        return self.removed_frames > 0

    @property
    def removed_ms(self) -> float:
        return self.removed_frames * 1000.0 / self.sample_rate

    @property
    def speech_start_ms(self) -> float | None:
        if self.speech_start_frame is None:
            return None
        return self.speech_start_frame * 1000.0 / self.sample_rate

    @property
    def output_start_frame(self) -> int:
        return self.removed_frames


def _normalized_mono_power(audio: np.ndarray) -> np.ndarray:
    if audio.ndim == 1:
        channels = audio[:, np.newaxis]
    elif audio.ndim == 2:
        channels = audio
    else:
        raise ValueError("audio must have shape (frames,) or (frames, channels)")

    if np.issubdtype(channels.dtype, np.integer):
        limit = max(abs(np.iinfo(channels.dtype).min), np.iinfo(channels.dtype).max)
        normalized = channels.astype(np.float64) / limit
    else:
        normalized = channels.astype(np.float64, copy=False)

    normalized = np.nan_to_num(normalized, nan=0.0, posinf=1.0, neginf=-1.0)
    return np.mean(np.square(normalized), axis=1)


def _normalized_frame_peak(audio: np.ndarray) -> np.ndarray:
    if audio.ndim == 1:
        channels = audio[:, np.newaxis]
    elif audio.ndim == 2:
        channels = audio
    else:
        raise ValueError("audio must have shape (frames,) or (frames, channels)")

    if np.issubdtype(channels.dtype, np.integer):
        limit = max(abs(np.iinfo(channels.dtype).min), np.iinfo(channels.dtype).max)
        normalized = channels.astype(np.float64) / limit
    else:
        normalized = channels.astype(np.float64, copy=False)

    normalized = np.nan_to_num(normalized, nan=0.0, posinf=1.0, neginf=-1.0)
    return np.max(np.abs(normalized), axis=1)


def _first_sample_threshold_frame(
    audio: np.ndarray,
    config: SilenceTrimConfig,
) -> int | None:
    if len(audio) == 0:
        return None

    threshold = config.sample_threshold / 32768.0
    active = _normalized_frame_peak(audio) > threshold
    found = np.flatnonzero(active)
    if found.size == 0:
        return None
    return int(found[0])


def _first_sustained_window(
    power: np.ndarray,
    sample_rate: int,
    config: SilenceTrimConfig,
) -> int | None:
    if power.size == 0:
        return None

    window_frames = max(1, round(config.window_ms * sample_rate / 1000.0))
    hop_frames = max(1, window_frames // 4)
    threshold = 10.0 ** (config.threshold_dbfs / 20.0)

    starts = np.arange(0, power.size, hop_frames, dtype=np.int64)
    ends = np.minimum(starts + window_frames, power.size)
    cumulative = np.concatenate(([0.0], np.cumsum(power, dtype=np.float64)))
    rms = np.sqrt((cumulative[ends] - cumulative[starts]) / (ends - starts))
    active = rms >= threshold

    minimum_frames = max(1, round(config.min_speech_ms * sample_rate / 1000.0))
    required_windows = max(
        1,
        math.ceil(max(0, minimum_frames - window_frames) / hop_frames) + 1,
    )

    run_start = 0
    run_length = 0
    for index, is_active in enumerate(active):
        if is_active:
            if run_length == 0:
                run_start = index
            run_length += 1
            if run_length >= required_windows:
                return int(starts[run_start])
        else:
            run_length = 0
    return None


def trim_leading_silence(
    audio: np.ndarray,
    sample_rate: int,
    config: SilenceTrimConfig | None = None,
) -> tuple[np.ndarray, SilenceTrimResult]:
    """Return audio cropped to a small pre-roll before the first sustained sound."""

    if sample_rate <= 0:
        raise ValueError("sample_rate must be greater than 0")

    config = config or SilenceTrimConfig()
    samples = np.asarray(audio)
    if samples.ndim not in (1, 2):
        raise ValueError("audio must have shape (frames,) or (frames, channels)")

    original_frames = len(samples)
    if config.mode == "sample":
        speech_start = _first_sample_threshold_frame(samples, config)
    else:
        speech_start = _first_sustained_window(
            _normalized_mono_power(samples),
            sample_rate,
            config,
        )
    if speech_start is None:
        return samples, SilenceTrimResult(
            original_frames=original_frames,
            output_frames=original_frames,
            sample_rate=sample_rate,
            speech_found=False,
            speech_start_frame=None,
            removed_frames=0,
        )

    keep_frames = round(config.keep_ms * sample_rate / 1000.0)
    first_output_frame = max(0, speech_start - keep_frames)
    minimum_trim_frames = round(config.min_trim_ms * sample_rate / 1000.0)
    if first_output_frame < minimum_trim_frames:
        first_output_frame = 0

    return samples[first_output_frame:], SilenceTrimResult(
        original_frames=original_frames,
        output_frames=original_frames - first_output_frame,
        sample_rate=sample_rate,
        speech_found=True,
        speech_start_frame=speech_start,
        removed_frames=first_output_frame,
    )


def trim_wav_file(
    path: str | Path,
    *,
    config: SilenceTrimConfig | None = None,
    apply: bool = False,
) -> SilenceTrimResult:
    """Analyze a WAV and optionally replace it atomically with the cropped audio."""

    wav_path = Path(path)
    info = sf.info(wav_path)
    audio, sample_rate = sf.read(wav_path, dtype="float32", always_2d=False)
    trimmed, result = trim_leading_silence(audio, sample_rate, config)
    if not apply or not result.changed:
        return result

    source_mode = stat.S_IMODE(wav_path.stat().st_mode)
    temporary_path: Path | None = None
    try:
        with tempfile.NamedTemporaryFile(
            prefix=f".{wav_path.stem}.",
            suffix=".wav",
            dir=wav_path.parent,
            delete=False,
        ) as temporary:
            temporary_path = Path(temporary.name)

        sf.write(
            temporary_path,
            trimmed,
            sample_rate,
            format=info.format,
            subtype=info.subtype,
            endian=info.endian,
        )
        if info.format in ("WAV", "WAVEX"):
            try:
                _, _, metadata = inspect_wav(wav_path.read_bytes())
            except ValueError:
                metadata = {}
            if metadata:
                temporary_path.write_bytes(with_metadata(temporary_path.read_bytes(), metadata))
        os.chmod(temporary_path, source_mode)
        os.replace(temporary_path, wav_path)
    finally:
        if temporary_path is not None and temporary_path.exists():
            temporary_path.unlink()

    return result
