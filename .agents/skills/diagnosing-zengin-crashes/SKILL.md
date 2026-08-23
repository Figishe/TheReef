---
name: diagnosing-zengin-crashes
description: Diagnose Gothic 1 ZenGin, Union, plugin, Spacer, and mod runtime crashes from zSpy and Windows crash evidence. Use when the user asks why the game or editor crashed, failed during startup or loading, or stopped at a particular engine subsystem.
---

# Diagnosing ZenGin Crashes

Start from a frozen copy of the runtime evidence. Do not infer causality from recent source edits before establishing the actual crash boundary.

## Isolate the log first

1. Before reading, searching, tailing, or parsing the installed log, run `scripts/snapshot-zspy-log.ps1` from the repository root.
2. By default the source is `C:\Program Files (x86)\Steam\steamapps\common\Gothic\system\zSPYdefault.log` and snapshots go to the ignored `tmp\zspy-crashes\` directory.
3. Analyze only the returned snapshot path. The installed `zSPYdefault.log` is a cumulative live file and may continue changing while Gothic or zSpy runs.
4. Never clear, truncate, move, rename, or delete the installed log as part of diagnosis. Copying it is authorized by the diagnostic request; destructive rotation or cleanup requires a separate explicit request.
5. Report the source modification time, captured byte count, snapshot path, and hash so the evidence can be identified later.

If the default installation does not exist, resolve the active Gothic installation from repository launch configuration before asking the user. Pass the discovered path through `-SourcePath` rather than changing the script default.

## Select the latest crash session

- Treat the snapshot as multiple sessions until the content proves otherwise. Locate the latest credible application/startup boundary and analyze from there to the end.
- Correlate session markers with timestamps, world/save loading, parser startup, engine initialization, and the source file modification time. Do not treat an old fatal line or recurring warning as evidence for the latest crash merely because it appears in the file.
- State how confidently the latest session was isolated. If there is no unambiguous boundary, show the competing boundary candidates and keep conclusions provisional.
- If the snapshot timestamp or final events do not match the reported reproduction, say the zSpy evidence is stale or incomplete. Inspect Windows Error Reporting/Application Error events or a crash dump for the matching time instead of forcing a conclusion from the log.

## Diagnose from evidence outward

1. Extract the final portion of the latest session plus fatal, exception, assertion, access-violation, parser, missing-resource, and plugin/module messages within that session.
2. Identify the last successful subsystem boundary and the first concrete failure. Separate the crash signature from earlier warnings and incidental cleanup errors.
3. When Windows crash evidence exists, record the faulting executable/module, exception code, fault offset, and event time. A native module signature can be more authoritative than the last zSpy message.
4. Only after identifying a concrete symbol, resource, script function, plugin, or startup stage, inspect the relevant repository and installed configuration. Keep mock/parser success, authored source state, packaged artifacts, and live ZenGin behavior as separate evidence layers.
5. Prefer a narrow causal explanation with an explicit confidence level. List plausible alternatives only when the evidence genuinely leaves them open, and give the smallest discriminating reproduction or check for each.

Do not modify scripts, binaries, configuration, saves, or the installed game during a diagnosis-only request. If the user asks for a fix too, establish the cause first and preserve unrelated worktree changes.

## Report

Lead with the result and include:

- which isolated snapshot was analyzed and whether it is fresh;
- the latest-session boundary and crash signature;
- the last successful action and first failure;
- the most likely cause, confidence, and source/runtime evidence supporting it;
- the next smallest verification step, or a clear statement that the available evidence is insufficient.
