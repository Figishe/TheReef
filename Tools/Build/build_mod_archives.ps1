param(
    [string]$RepositoryRoot = (Resolve-Path "$PSScriptRoot\..\..").Path,
    [string]$GothicRoot = "C:\Program Files (x86)\Steam\steamapps\common\Gothic",
    [string]$StagingRoot = (Join-Path $PSScriptRoot "out\workshop"),
    [switch]$DryRun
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
    "--gothic-root", $GothicRoot,
    "--staging-root", $StagingRoot
)

if ($DryRun) {
    $argsList += "--dry-run"
}

& $python @argsList
