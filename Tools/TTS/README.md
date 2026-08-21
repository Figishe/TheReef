# TheReef TTS tools

## Leading-silence correction

`TtsInference` trims leading silence from newly generated WAV files by default.
By default it uses a conservative near-zero PCM sample detector: the prefix is
treated as silence while every frame stays within `+-4` on a signed PCM16 scale.
It retains 20 ms of pre-roll so that the first consonant is not clipped.
Trailing audio is not changed.

To inspect existing WAV files without changing them:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\trim_leading_silence.py Tools\TTS\vo
```

To atomically replace every matching WAV under the specified directory:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\trim_leading_silence.py Tools\TTS\vo --apply
```

Files can be passed individually or as multiple paths. Directory scans are
recursive. Use `--verbose` for per-file results, `--top 20` for the largest
prefixes, and `--help` for detection parameters such as `--sample-threshold`,
`--mode rms`, `--threshold-dbfs`, and `--keep-ms`.

The default `--sample-threshold 4` is approximately `-78.3 dBFS` peak on PCM16
audio. The older sustained-energy detector is still available:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\trim_leading_silence.py Tools\TTS\vo --mode rms --threshold-dbfs -45
```

New audio produced by `TtsInference` is automatically trimmed with the
sustained-energy detector at `-70 dBFS`, using a 10 ms analysis window,
20 ms minimum sustained signal, and 20 ms of preserved pre-roll. Pass an
explicit `SilenceTrimConfig` to override these generation defaults.

Automatic trimming can be disabled for an experiment with:

```python
inference = TtsInference(model, path_to_samples, out_path, trim_silence=False)
```
