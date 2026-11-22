param(
    [string]$RepositoryRoot = (Resolve-Path "$PSScriptRoot\..\..").Path,
    [string]$GothicRoot,
    [string]$StagingRoot = (Join-Path $PSScriptRoot "out\workshop"),
    [switch]$DryRun,
    [hashtable]$LanguageGothicRoots = @{}
)

$ErrorActionPreference = "Stop"

$python = Join-Path $RepositoryRoot "Tools\DaedalusMock\.venv\Scripts\python.exe"
if (-not (Test-Path -LiteralPath $python)) {
    $python = "python"
}

$argsList = @(
    "-m", "Tools.Build.build_workshop",
    "build-mods",
    "--repository-root", $RepositoryRoot,
    "--staging-root", $StagingRoot
)

if ($GothicRoot) { $argsList += @("--gothic-root", $GothicRoot) }

foreach ($language in $LanguageGothicRoots.Keys) {
    $argsList += @("--language-gothic-root", "$language=$($LanguageGothicRoots[$language])")
}

if ($DryRun) {
    $argsList += "--dry-run"
}

& $python @argsList
if ($LASTEXITCODE -ne 0) { throw "Archive build failed with exit code $LASTEXITCODE" }
