param(
    [string]$RepositoryRoot = (Resolve-Path "$PSScriptRoot\..\..").Path,
    [string]$GothicRoot,
    [string]$Uploader,
    [string]$StagingRoot = (Join-Path $PSScriptRoot "out\workshop"),
    [string]$Preview = (Join-Path $PSScriptRoot "preview.jpg"),
    [string]$WorkshopId = "",
    [string]$LocalWorkshopConfig = (Join-Path $PSScriptRoot "workshop.local.json"),
    [string]$Title = "The Reef Dev",
    [string]$Description = "Private dev build",
    [string]$Tags = "Standalone",
    [string]$ChangeNote = "",
    [switch]$DryRun,
    [switch]$Execute,
    [hashtable]$LanguageGothicRoots = @{}
)

$ErrorActionPreference = "Stop"

$python = Join-Path $RepositoryRoot "Tools\DaedalusMock\.venv\Scripts\python.exe"
if (-not (Test-Path -LiteralPath $python)) {
    $python = "python"
}

$argsList = @(
    "-m", "Tools.Build.build_workshop",
    "deploy",
    "--repository-root", $RepositoryRoot,
    "--staging-root", $StagingRoot,
    "--preview", $Preview,
    "--local-workshop-config", $LocalWorkshopConfig,
    "--title", $Title,
    "--description", $Description,
    "--tags", $Tags
)

if ($Uploader) { $argsList += @("--uploader", $Uploader) }
if ($GothicRoot) { $argsList += @("--gothic-root", $GothicRoot) }

foreach ($language in $LanguageGothicRoots.Keys) {
    $argsList += @("--language-gothic-root", "$language=$($LanguageGothicRoots[$language])")
}

if ($WorkshopId) {
    $argsList += @("--workshop-id", $WorkshopId)
}

if ($ChangeNote) {
    $argsList += @("--change-note", $ChangeNote)
}

if ($DryRun) {
    $argsList += "--dry-run"
}

if ($Execute) {
    $argsList += "--execute"
}

& $python @argsList
if ($LASTEXITCODE -ne 0) { throw "Workshop deploy failed with exit code $LASTEXITCODE" }
