---
name: thereef-upload-to-workshop
description: Publish or update TheReef on Steam Workshop. Use for staged uploads, combined build and deploy, uploader failures, and Workshop Launcher language or world binding diagnostics.
---

# Upload TheReef to Steam Workshop

## Choose the package

- For build and deploy, first load [thereef-build](../thereef-build/SKILL.md) for build inputs, freshness and package checks. Use `Tools\Build\deploy_workshop.ps1` for a combined operation, or run the local build wrapper followed by the upload-only wrapper.
- For upload-only, use the requested staging directory or `Tools/Build/out/workshop` by default. Check that `Content` and `languages.yaml` are present, that every mapped INI and its referenced archives exist, and that the staged build matches the requested revision and languages.

## Upload

1. Read the Workshop section of [Tools/Build/README.md](../../../Tools/Build/README.md). Use the requested item ID or the existing project item from `Tools/Build/workshop.local.json`. Pass `-WorkshopId` explicitly to `upload_workshop.ps1` when updating an existing item. Preserve the requested changenote verbatim.
2. Preflight with `deploy_workshop.ps1 -DryRun` for combined deploy or `upload_workshop.ps1` without `-Execute` for upload-only. Check the operation, item ID, content path, preview and changenote.
3. Run with `-Execute` once publication is requested and preflight passes. Require `Success! Item submitted: <expected id>` or equivalent explicit confirmation. If a recoverable uploader failure follows a successful build, retry with the upload-only wrapper. If Steam requires sign-in or Steam Guard, ask the user to complete it.

## Launcher diagnosis

- Compare `languages.yaml` with the staged INIs and their archive lists. Treat `launcher/mods.yml` as local state.
- Inspect `launcher/logs.txt` for `selectedMod`, the actual `-game:` INI and the loaded world. Reproduce through the Workshop Launcher with the packaged content and standard launch options.
