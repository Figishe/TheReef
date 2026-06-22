# Dialogue Audit Display Paths

## Goal

Make dialogue-audit diagnostics easier to scan by printing repository-relative paths instead of absolute Windows paths.

## Design

Path shortening belongs to the CLI presentation layer. `Finding.source_path` remains unchanged so audits, sorting, and fixes retain their existing path semantics.

When printing a finding:

- paths under `Gothic/_work/data/Scripts` are shown relative to that directory;
- paths under `Gothic/_work/data/Sounds` are shown relative to that directory;
- other paths inside the repository are shown relative to the repository root;
- paths outside the repository remain unchanged;
- source line numbers continue to follow the displayed path.

For example, an absolute script location ending in `Gothic/_work/data/Scripts/Content/Story/ZS/ZS_FollowPC_SearchPlanks.d:134` is printed as `Content/Story/ZS/ZS_FollowPC_SearchPlanks.d:134`.

## Testing

CLI tests will cover script paths, sound paths, ordinary repository paths, and paths outside the repository. Existing audit-model tests continue to verify that stored source paths are unchanged.
