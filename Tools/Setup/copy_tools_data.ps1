[CmdletBinding()]
param(
    [string]$Destination = "C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\tools\data"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$sourceDir = Join-Path $repoRoot "Gothic/_work/Tools/data"
$files = @("THEREEF.PML", "MATLIB.INI")

foreach ($file in $files) {
    $source = Join-Path $sourceDir $file
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
        throw "Missing tools data file: $source"
    }
}

New-Item -ItemType Directory -Path $Destination -Force | Out-Null
foreach ($file in $files) {
    Copy-Item -LiteralPath (Join-Path $sourceDir $file) -Destination (Join-Path $Destination $file) -Force
}
Write-Host "Copied THEREEF.PML and MATLIB.INI to $Destination"
