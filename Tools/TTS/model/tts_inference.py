import os
import re
import io
from pathlib import Path

import torch
import soundfile as sf
from qwen_tts import Qwen3TTSModel

from tqdm import tqdm

from model.dialogue_model import DialogueModel, filter_dialogue_sections
from model.file_utils import get_versioned_file
from model.audio_postprocessing import SilenceTrimConfig, trim_leading_silence
from model.vo_wav import atomic_write, with_metadata

import pandas as pd
import sounddevice as sd
import numpy as np

class TtsInference:

    def __init__(
        self,
        model,
        path_to_samples: str,
        out_path: str,
        *,
        trim_silence: bool = True,
        silence_trim_config: SilenceTrimConfig | None = None,
    ):
        self.model = model
        self.path_to_samples = path_to_samples
        self.out_path = out_path
        self.trim_silence = trim_silence
        self.silence_trim_config = silence_trim_config or SilenceTrimConfig(
            mode="rms",
            threshold_dbfs=-70.0,
        )

    BATCH_SIZE = 8

    ref_cache = {}

    def load_reference(self, speaker, mood):
        base_path = f"{self.path_to_samples}/{speaker}/{mood}"
        audio_path = base_path + ".WAV"
        text_path = base_path + ".txt"

        if not os.path.exists(audio_path):
            raise FileNotFoundError(audio_path)

        if not os.path.exists(text_path):
            raise FileNotFoundError(text_path)

        with open(text_path, "r", encoding="utf-8") as f:
            ref_text = f.read().strip()

        return audio_path, ref_text


    def load_reference_cached(self, speaker, mood):
        key = (speaker, mood)
        ref_cache = self.ref_cache

        if key in ref_cache:
            return ref_cache[key]

        try:
            ref_cache[key] = self.load_reference(speaker, mood)
        except:
            # fallback
            if mood != "neutral":
                print(f"No reference for {speaker}/{mood}, fallback to neutral")
                ref_cache[key] = self.load_reference(speaker, "neutral")
            else:
                raise Exception(f"No reference for {speaker}/{mood}")

        return ref_cache[key]

    def split_batches(self, df_group, batch_size):
        for i in range(0, len(df_group), batch_size):
            yield df_group.iloc[i:i+batch_size]


    def generate_batch(self, texts, ref_audio, ref_text):
        return self.model.generate_voice_clone(
            text=texts,
            language="Russian",
            ref_audio=ref_audio,
            ref_text=ref_text,
        )


    def save_batch(self, batch, wavs, sr, section_dirs, results):
        for j, (_, row) in enumerate(batch.iterrows()):
            section = row[DialogueModel.SECTION]
            vo_name = row[DialogueModel.VO_NAME]
            character = row[DialogueModel.NPC]

            dir_key = (character, section)
            if dir_key not in section_dirs:
                path = os.path.join(self.out_path, character, section)
                os.makedirs(path, exist_ok=True)
                section_dirs[dir_key] = path

            out_dir = section_dirs[dir_key]
            out_path = os.path.join(out_dir, f"{vo_name}.wav")

            try:
                audio = wavs[j]
                if self.trim_silence:
                    audio, _ = trim_leading_silence(
                        audio,
                        sr,
                        self.silence_trim_config,
                    )
                metadata = {
                    "vo_name": vo_name,
                    "subtitle": row.get(DialogueModel.LINE),
                    "tts_spoken_text": row[DialogueModel.LINE_TTS],
                }
                for field in ("text_override", "mood_override", "original_subtitle"):
                    if field in row and pd.notna(row[field]):
                        metadata[field] = row[field]
                buffer = io.BytesIO()
                sf.write(buffer, audio, sr, format="WAV")
                data = with_metadata(buffer.getvalue(), metadata)
                while True:
                    candidate = get_versioned_file(out_path)
                    try:
                        atomic_write(Path(candidate), data, replace=False)
                    except FileExistsError:
                        continue
                    results.append(candidate)
                    break
            except Exception as e:
                print(f"\n?? Save failed {vo_name}: {e}")


    def process_group(self, group, speaker, mood, section_dirs, results, batch_size, pbar):
        try:
            ref_audio, ref_text = self.load_reference_cached(speaker, mood)
        except Exception as e:
            print(f"\n? Reference load failed [{speaker}/{mood}]: {e}")
            pbar.update(len(group))
            pbar.set_postfix(saved=len(results), refresh=False)
            return

        for batch in self.split_batches(group, batch_size):
            texts = batch[DialogueModel.LINE_TTS].tolist()

            try:
                wavs, sr = self.generate_batch(texts, ref_audio, ref_text)
            except Exception as e:
                print(f"\n? Batch failed [{speaker}/{mood}]: {e}")
            else:
                self.save_batch(batch, wavs, sr, section_dirs, results)
            finally:
                pbar.update(len(batch))
                pbar.set_postfix(saved=len(results), refresh=False)


    def generate(self, df, batch_size: int | None = None):
        if batch_size is None:
            batch_size = self.BATCH_SIZE
        if batch_size <= 0:
            raise ValueError("batch_size must be greater than zero")

        df = df.sort_values(by=[DialogueModel.SECTION, DialogueModel.LINE_ID]).reset_index(drop=True)

        section_dirs = {}
        results = []

        grouped = df.groupby([DialogueModel.CHARACTER, DialogueModel.MOOD])

        with tqdm(total=len(df), desc="WAV generation", unit="line") as pbar:
            pbar.set_postfix(saved=0, refresh=False)
            for (speaker, mood), group in grouped:
                self.process_group(group, speaker, mood, section_dirs, results, batch_size, pbar)

        return results

    def generate_all_but_approved(self, df):
        df = df[df[DialogueModel.APPROVED_VO].isna()]
        self.generate(df)

    @staticmethod
    def _normalize_line_lookup(text: str) -> str:
        text = re.sub(r"[,.]", "", str(text).casefold())
        return " ".join(text.split())

    def generate_single(
        self,
        df,
        vo_name: str | None = None,
        text_override: str = None,
        mood_override: str = None,
        n_attempts: int = 8,
        *,
        line_text: str | None = None,
    ):
        if (vo_name is None) == (line_text is None):
            raise ValueError("Specify exactly one of vo_name or line_text")

        if line_text is not None:
            normalized_line = self._normalize_line_lookup(line_text)
            normalized_lines = df[DialogueModel.LINE].map(self._normalize_line_lookup)
            df_fixed_line = df[normalized_lines.str.contains(normalized_line, regex=False)]
        else:
            df_fixed_line = df[df[DialogueModel.VO_NAME] == vo_name]

        if df_fixed_line.empty:
            selector = f"line_text={line_text!r}" if line_text is not None else f"vo_name={vo_name!r}"
            raise ValueError(f"Dialogue line not found for {selector}")
        if len(df_fixed_line) > 1:
            vo_names = ", ".join(df_fixed_line[DialogueModel.VO_NAME].tolist())
            raise ValueError(f"Dialogue line is ambiguous; matching VO names: {vo_names}")

        if text_override is not None:
            df_fixed_line = df_fixed_line.copy()
            df_fixed_line[DialogueModel.LINE_TTS] = text_override
            df_fixed_line["text_override"] = text_override

        if mood_override is not None:
            df_fixed_line = df_fixed_line.copy()
            df_fixed_line[DialogueModel.MOOD] = mood_override
            df_fixed_line["mood_override"] = mood_override

        df_repeated = pd.concat([df_fixed_line] * n_attempts, ignore_index=True)
        self.generate(df_repeated)

    def generate_sections(
        self,
        df,
        section_re: str,
        n_attempts: int = 1,
        skip_approved: bool = True,
        batch_size: int | None = None,
        min_approved_score: float | None = None,
    ):
        df_sections = filter_dialogue_sections(
            df,
            section_re,
            skip_approved=skip_approved,
            min_approved_score=min_approved_score,
        )
        df_repeated = pd.concat([df_sections] * n_attempts, ignore_index=True)
        if batch_size is None:
            return self.generate(df_repeated)
        return self.generate(df_repeated, batch_size=batch_size)

    def stream_realtime_voice(self, text, ref_audio=None, ref_text=None, **kwargs):
        samplerate = 24000 

        ref_audio, ref_text = self.load_reference_cached("HERO", "neutral")
        prompt = self.model.create_voice_clone_prompt(
            ref_audio=ref_audio,
            ref_text=ref_text,
        )        

        streaming_params = {
            "emit_every_frames": 12,
            "decode_window_frames": 80,
            "first_chunk_emit_every": 5,
            "first_chunk_decode_window": 48,
            "first_chunk_frames": 48,
        }
        
        streaming_params.update(kwargs)

        stream = sd.OutputStream(samplerate=24000, channels=1, dtype='float32')
        stream.start()

        print("Start streaming...")
        for chunk, sr in self.model.stream_generate_voice_clone(
            text=text,
            language="russian",
            voice_clone_prompt=prompt,
            **streaming_params
        ):
            stream.write(np.array(chunk, dtype='float32'))

        stream.stop()
        stream.close()
