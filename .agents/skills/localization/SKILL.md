---
name: localization
description: Localize TheReef for an additional language and synchronize new content from main into the corresponding language branch.
---

# TheReef Localization

- Use a dedicated `main-<LANGUAGE_CODE>` branch and eq worktree for each additional language.
- For `Obsidian` submodule with dialogue line sources also use `main-<LANGUAGE_CODE>` branch.
- Synchronize new content only from `main` into the corresponding language branch. Translate the incoming content there after synchronization.
- For dialogues, use `Obsidian` markdown as a source of truth. Translate md files first.
- Dialogue lines are then placed in script comments after `AI_Output` calls with corresponding OutputUnit ID. 
