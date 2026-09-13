---
name: diagnosing-zengin-logs
description: Diagnose Gothic 1 ZenGin, Union, plugin, Spacer, and mod problems from zSpy and other runtime logs. Use for any request to inspect a reproduction in the logs (including «посмотри репру в логе»), investigate incorrect behavior, errors, hangs, startup or loading failures, or crashes; a crash or dump is not required.
---

# Diagnosing ZenGin Problems from Logs

Start from the reported symptom and a frozen copy of the runtime evidence. Apply this workflow to log-based reproduction requests even when the game continues running and no fatal error appears. Do not infer causality from recent source edits before locating the relevant runtime events.

## Isolate the log first

1. Before reading, searching, tailing, or parsing the installed log, create a frozen snapshot from the repository root:
   - when PowerShell is available, run `.agents/skills/diagnosing-zengin-logs/scripts/snapshot-zspy-log.ps1`;
   - otherwise, including on macOS without PowerShell, run `python3 .agents/skills/diagnosing-zengin-logs/scripts/snapshot-zspy-log.py`.
2. Both scripts copy only the bytes present when the source is opened and place snapshots in the ignored `tmp/zspy-crashes/` directory. Their platform defaults are `C:\Program Files (x86)\Steam\steamapps\common\Gothic\system\zSPYdefault.log` on Windows and `/Volumes/Gothic/system/zspy.log` on macOS.
3. Analyze only the returned snapshot path. The installed source log is a cumulative live file and may continue changing while Gothic or zSpy runs.
4. Never clear, truncate, move, rename, or delete the installed log as part of diagnosis. Copying it is authorized by the diagnostic request; destructive rotation or cleanup requires a separate explicit request.
5. Report the source modification time, captured byte count, snapshot path, and hash so the evidence can be identified later.

If the default installation does not exist, resolve the active Gothic installation from repository launch configuration before asking the user. Pass the discovered path through `-SourcePath` for PowerShell or `--source-path` for Python rather than changing the script default. Do not install PowerShell merely to take a snapshot.

## Locate the reported reproduction

- Treat the snapshot as multiple sessions until the content proves otherwise. Use the session and reproduction time specified by the user; otherwise start with the latest credible application/startup boundary. Within that session, locate the reported action and its surrounding events, which need not be at the end of the log.
- Correlate session markers with timestamps, world/save loading, parser startup, engine initialization, and the source file modification time. Do not treat an old fatal line or recurring warning as evidence for the reported problem merely because it appears in the file.
- State how confidently the relevant session and reproduction interval were isolated. If there is no unambiguous boundary, show the competing boundary candidates and keep conclusions provisional.
- If the snapshot timestamp or relevant events do not match the reported reproduction, say the log evidence is stale or incomplete. For a crash, inspect Windows Error Reporting/Application Error events or a matching dump if available. For other symptoms, identify the missing event or state and the smallest targeted reproduction or logging change needed; do not require a crash dump.

## Diagnose from evidence outward

1. Extract the reproduction interval with surrounding context. Follow relevant script, AI, quest, input, resource, or subsystem messages even when they are informational. Include errors and warnings from the same session where they help explain the symptom.
2. Compare the expected action or state transition with the observed sequence. Identify the last confirmed successful action and the first concrete deviation, or state that the log does not expose it. For a crash, separate the crash signature from earlier warnings and incidental cleanup errors. The last log line alone does not prove the cause of a hang or failure.
3. When Windows crash evidence exists, record the faulting executable/module, exception code, fault offset, and event time. A native module signature can be more authoritative than the last zSpy message.
4. Only after identifying a concrete symbol, resource, script function, plugin, or startup stage, inspect the relevant repository and installed configuration. Keep mock/parser success, authored source state, packaged artifacts, and live ZenGin behavior as separate evidence layers.
5. Prefer a narrow causal explanation with an explicit confidence level. List plausible alternatives only when the evidence genuinely leaves them open, and give the smallest discriminating reproduction or check for each.

Do not modify scripts, binaries, configuration, saves, or the installed game during a diagnosis-only request. If the user asks for a fix too, establish the cause first and preserve unrelated worktree changes.

## Report

Lead with the result and include:

- which isolated snapshot was analyzed and whether it is fresh;
- the relevant session and reproduction interval, with a crash signature only when applicable;
- the expected behavior, last confirmed successful action, and first observed deviation;
- the most likely cause, confidence, and source/runtime evidence supporting it;
- the next smallest verification step, or a clear statement that the available evidence is insufficient.
