param(
    [string]$RepositoryRoot = (Resolve-Path "$PSScriptRoot\..\..").Path,
    [string]$GothicRoot = "C:\Program Files (x86)\Steam\steamapps\common\Gothic",
    [string]$StagingRoot = (Join-Path $PSScriptRoot "out\workshop"),
    [string]$Preview = (Join-Path $PSScriptRoot "preview.jpg"),
    [string]$WorkshopId = "",
    [string]$Title = "The Reef Dev",
    [string]$Description = "Private dev build",
    [string]$Tags = "Standalone",
    [string]$ChangeNote = "",
    [switch]$Execute
)

$ErrorActionPreference = "Stop"

$python = Join-Path $RepositoryRoot "Tools\DaedalusMock\.venv\Scripts\python.exe"
if (-not (Test-Path -LiteralPath $python)) {
    $python = "python"
}

$uploader = Join-Path $GothicRoot "launcher\GothicSteamWorkshopUploader.exe"
$content = Join-Path $StagingRoot "Content"
$languages = Join-Path $StagingRoot "languages.yaml"

$argsList = @(
    "-m", "Tools.Build.build_workshop",
    "upload",
    "--uploader", $uploader,
    "--content", $content,
    "--preview", $Preview,
    "--languages", $languages,
    "--title", $Title,
    "--description", $Description,
    "--tags", $Tags
)

if ($WorkshopId) {
    $argsList += @("--workshop-id", $WorkshopId)
}

if ($ChangeNote) {
    $argsList += @("--change-note", $ChangeNote)
}

if ($Execute) {
    $argsList += "--execute"
}

& $python @argsList
