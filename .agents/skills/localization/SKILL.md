---
name: localization
description: Localize TheReef for an additional language and synchronize new content from main into the corresponding language branch. Use when asked to translate mod content into another language, for ex. into Polish.
---

# TheReef Localization

## Branches and worktrees

- Use a dedicated `main-<LANGUAGE_CODE>` branch and eq worktree for each additional language. Do not make changes in `main` while working with localization.
- For `Obsidian` submodule with dialogue line sources also use `main-<LANGUAGE_CODE>` branch.
- Synchronize new content only from `main` into the corresponding language branch. Translate the incoming content there after synchronization.

## Encodings

Daedalus relies on different encodings:
- CP1251 for Russian scripts
- CP1250 for Polish scripts

To detect untranslated text you can run `Tools\TTS\.venv\Scripts\python.exe Tools\TTS\find_russian.py`. Review the reported `.d` and `.src` lines for untranslated and do not commit partially translated `.d` files since it would mess encoding detection later.


## Dialogue line translations

For dialogues, use `Obsidian/Story/Dialogues` Markdown as the source of truth and translate it first. This includes TheReef dialogue assigned to SVM slots in `SVM.d`: match each `DIA_...` OutputUnit ID to its Obsidian row. For classic `SVM_...` IDs, use the target-language Unified Gothic 1 scripts.

1. Translate the `Реплика` cells in Obsidian. Keep dialogue and section IDs, speaker tokens, and row order so the generated OU IDs stay stable.
2. Clear `VO` cells upon translation: TTS is not yet generated for a new language so it has no score
3. From the language worktree root, export the translated replies and preview the changes. Replace `<script-path>` with a `.d` file or directory whose input encoding is known.

   ```powershell
   Tools\TTS\.venv\Scripts\python.exe Tools\TTS\export_ou.py --output ou-translations.txt
   Tools\TTS\.venv\Scripts\python.exe Tools\TTS\apply_ou.py ou-translations.txt --scripts-root "<script-path>" --dry-run
   ```

4. Review `UNMATCHED` IDs within the selected scope. If encoding fails, translate the remaining Russian text at the reported locations and retry. Once the preview is correct, rerun without `--dry-run` and review the Git diff.
5. `apply_ou.py` updates `AI_Output` comments. Copy the translated SVM lines into the matching `DIA_...` assignment comments in `SVM.d` and preserve their IDs. For `C_INFO.description` and `Info_AddChoice`, match the dialogue text or use a shorter version if needed.
6. Run the read-only TTS Audit from the language worktree root after synchronizing Markdown and Daedalus. The command below selects script findings.

   ```powershell
   Tools\TTS\.venv\Scripts\python.exe -X utf8 Tools\TTS\dialogue_sync.py audit --error-type MISSING_SCRIPT_OUTPUT --error-type UNEXPECTED_SCRIPT_OUTPUT --error-type SCRIPT_TEXT_MISMATCH --error-type SCRIPT_SPEAKER_MISMATCH
   ```

   If the language worktree has no TTS virtual environment, use the Python executable from the main worktree's TTS virtual environment and keep the path to `dialogue_sync.py` in the language worktree. The audit reads Daedalus as CP1251, so it can report false text mismatches for Polish. For CP1250 files, verify reported text differences by comparing the Obsidian line and the script comment decoded as CP1250.

## Misc script text translations

Localizable text is not limited to dialogues. It also includes diary entries, instance names and descriptions, etc. Prefer `Unified g1 scripts` vanilla references when translating them, translate only original TheReef texts from scratch.
