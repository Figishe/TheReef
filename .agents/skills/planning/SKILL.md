---
name: planning
description: Understand and plan TheReef's current and future project scope using the complete Obsidian TODO list and current Git changes. Use before planning new tasks, prioritizing work, reviewing ongoing scope, or updating the task list.
---

# Planning

## Establish current scope before planning

- Read `Obsidian/TODO list.md` completely before every new planning pass. Do not substitute search results, excerpts, a remembered copy, or a truncated tool response. If output is truncated, read the remaining content before planning. If the note is unavailable, resolve access before proposing new tasks.
- Use this primitive Obsidian note as the task tracker. Preserve its existing format and Russian wording; open tasks currently use `#☑️`. Follow explicit completion markers and user decisions rather than assuming every historical entry remains open.
- Read linked design notes or relevant implementation only as needed to understand scope, dependencies, and actual completion. Distinguish tracked commitments, current user requests, and proposed future work. Do not silently promote suggestions into commitments or mark work complete without evidence.

## Reconcile worktree changes with open tasks

- Inspect Git status and unstaged diffs before planning; include untracked files and inspect changed submodules in their own repositories. Review staged changes separately so they are not mistaken for unstaged work. If access prevents inspection, report the coverage gap instead of treating the worktree as clean.
- Map each unstaged change to an open TODO task or an explicit current user request, using the diff and available context. Filename similarity alone is insufficient, especially for binary worlds, meshes, and textures.
- Flag changes with no supported task association as unclear, unsorted work. List the affected paths and explain the missing association. Recommend that the user revert them unless they identify the intended task or decide to track it. Do not automatically revert, delete, stage, or commit those changes.
- Do not invent tasks merely to legitimize unexplained changes. Keep ambiguous associations visibly uncertain and distinguish pre-existing work from changes made during the current task.

## Plan and maintain the tracker

- Explain the relevant current scope, the next actionable work, and future proposals with their dependencies or unresolved decisions. Keep the plan proportional to the request and avoid duplicating existing tasks.
- Edit the TODO list when requested or necessary for authorized task tracking; preserve unrelated entries. Before writing, recheck the file for concurrent changes, including mobile Obsidian edits.
- Whenever the assistant edits `Obsidian/TODO list.md`, completing the edit includes committing and pushing that change in the **Obsidian submodule**, so it can reach mobile Obsidian. This user instruction already authorizes that commit and push; do not ask for separate routine confirmation.
- Inspect Obsidian status, branch, upstream, and staged diff. Stage only the assistant's intended tracker changes; do not bundle unrelated edits or an existing staged change. If the same file contains unrelated user edits, isolate the intended hunks.
- Check the staged diff, then commit with a `[codex]` subject and explicit agent identity, for example `git -C Obsidian -c user.name="Codex AI" -c user.email="codex@local" commit -m "[codex] Update project TODO"`.
- Fetch and inspect upstream divergence before pushing. Preserve incoming mobile edits; reconcile safe changes and surface ambiguous conflicts. Never force-push. Push the intended commit to the configured upstream and verify it reached the remote. If access, authentication, or a conflict blocks synchronization, report that mobile visibility is not yet confirmed and what remains to finish.
- Report the resulting modified Obsidian gitlink in the parent repository; committing or pushing that parent pointer requires its own task scope. A parent commit alone does not publish the Obsidian changes.
