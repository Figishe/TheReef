"""Keep the default audio output open between VO previews."""

from dataclasses import dataclass
from math import gcd
from pathlib import Path

import numpy as np
from scipy.signal import resample_poly
import sounddevice as sd
import soundfile as sf


OUTPUT_WARMUP_SECONDS = 0.75


@dataclass
class Clip:
    path: Path
    samples: np.ndarray
    position: int = 0


class PreviewAudio:
    def __init__(self):
        self.stream = None
        self.clip = None
        self.warmup_frames = 0

    def open(self):
        if self.stream is not None and self.stream.active:
            return
        self.close()
        device = sd.query_devices(kind="output")
        rate = round(device["default_samplerate"])
        self.warmup_frames = round(rate * OUTPUT_WARMUP_SECONDS)
        stream = sd.OutputStream(
            device=device["index"], samplerate=rate, channels=min(2, device["max_output_channels"]),
            dtype="float32", latency="low", callback=self.fill_output,
        )
        try:
            stream.start()
        except sd.PortAudioError:
            stream.close(ignore_errors=True)
            raise
        self.stream = stream

    def fill_output(self, output, frames, time_info, status):
        output.fill(0)
        warmup = min(frames, self.warmup_frames)
        self.warmup_frames -= warmup
        # Keep a local reference so stop or a new selection cannot advance the new clip.
        clip = self.clip
        if clip is None:
            return
        count = min(frames - warmup, len(clip.samples) - clip.position)
        end = clip.position + count
        output[warmup:warmup + count] = clip.samples[clip.position:end]
        clip.position = end

    def is_playing(self, path):
        clip = self.clip
        return clip is not None and clip.path == path and clip.position < len(clip.samples)

    def play(self, path):
        self.open()
        samples, rate = sf.read(path, dtype="float32", always_2d=True)
        output_rate = round(self.stream.samplerate)
        if samples.shape[1] > self.stream.channels:
            samples = samples.mean(axis=1, keepdims=True)
        if rate != output_rate and len(samples):
            divisor = gcd(rate, output_rate)
            samples = resample_poly(samples, output_rate // divisor, rate // divisor, axis=0)
        self.clip = Clip(path, samples)

    def stop(self):
        self.clip = None

    def close(self):
        self.stop()
        if self.stream is not None:
            self.stream.close()
            self.stream = None
