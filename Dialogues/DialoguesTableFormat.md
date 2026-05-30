Xlsx file is originated at Google Sheets for easier access across devices. When dialogues are ready to be implemented, xlsx is downloaded from google manually and placed here.

Table header description:
- speaker: NPC who says a phrase (without NPC_ prefix)
- mood: voice preset used by TTS
- line: phrase text
- section: identifier grouping multiple lines in one continious dialogue	
- line_tts: text override for TTS because TTS could have pronouncial probmels, override gives more manual control to fix it
- approved_vo: approval mark, empty when not ready yet, could contain score if ready but not good enough


Tools working with this xlsx:
- `Tools/TTS/notebooks/generate_tts.ipynb` - for generating voiceovers via Qwen TTS model
- `Tools/TTS/notebooks/generate_d.ipynb` - for generating dialogue script placeholders