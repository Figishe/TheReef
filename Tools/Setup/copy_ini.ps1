[CmdletBinding()]
param(
    [string]$Destination
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (!$Destination) {
    $Destination = Join-Path (& "$PSScriptRoot/resolve_gothic_root.ps1") 'system'
}
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$sourceIni = Join-Path $repoRoot "Gothic/system/TheReef.ini"
$trailerIni = Join-Path $repoRoot "Gothic/system/TheReef_Trailer.ini"
$templateIni = Join-Path $repoRoot "Gothic/system/TheReef_test.ini"
$storyDebug = Join-Path $repoRoot "Gothic/_work/data/Scripts/Content/TheReef/StoryDebug.d"

# A one-byte encoding preserves the original INI bytes, including CP1251 text.
# Only ASCII script identifiers and INI section names are interpreted here.
$encoding = [System.Text.Encoding]::GetEncoding(28591)
$template = $encoding.GetString([System.IO.File]::ReadAllBytes($templateIni))
if (-not $template.Contains('{CHECKPOINT}')) {
    throw "Missing {CHECKPOINT} placeholder in $templateIni"
}
$script = $encoding.GetString([System.IO.File]::ReadAllBytes($storyDebug))
$script = [regex]::Replace($script, '(?s)/\*.*?\*/|//[^\r\n]*', '')
$dispatcher = [regex]::Match(
    $script,
    '(?ms)^\s*func\s+int\s+StoryDebug_ApplyCheckpoint\s*\([^)]*\)\s*\{.*?(?=^\s*func\s|\z)'
)
if (-not $dispatcher.Success) {
    throw "StoryDebug_ApplyCheckpoint was not found in $storyDebug"
}
$stages = @([regex]::Matches(
    $dispatcher.Value,
    'Hlp_StrCmp\s*\(\s*checkpoint\s*,\s*"([A-Za-z0-9_]+)"\s*\)'
) | ForEach-Object { $_.Groups[1].Value.ToUpperInvariant() } | Select-Object -Unique)
if ($stages.Count -eq 0) {
    throw "No story checkpoints found in StoryDebug_ApplyCheckpoint"
}

New-Item -ItemType Directory -Path $Destination -Force | Out-Null
Copy-Item -LiteralPath $sourceIni -Destination (Join-Path $Destination "TheReef.ini") -Force
Copy-Item -LiteralPath $trailerIni -Destination (Join-Path $Destination "TheReef_Trailer.ini") -Force

# Both fresh starts use the debug template with no story skip.
$worldPattern = '(?im)^(world=TheReef\\)[^\r\n]+'
$arrivalIni = $template.Replace('{CHECKPOINT}', '')
[System.IO.File]::WriteAllBytes((Join-Path $Destination "TheReef_arrival.ini"), $encoding.GetBytes($arrivalIni))
$criminalIni = [regex]::Replace($arrivalIni, $worldPattern, '${1}REEFINTRO.ZEN')
[System.IO.File]::WriteAllBytes((Join-Path $Destination "TheReef_intro_criminal.ini"), $encoding.GetBytes($criminalIni))

foreach ($stage in $stages) {
    $output = Join-Path $Destination ("TheReef_{0}.ini" -f $stage.ToLowerInvariant())
    $checkpointIni = $template.Replace('{CHECKPOINT}', $stage)
    if ($stage.StartsWith('INTRO_') -or $stage.StartsWith('OUTRO_')) {
        $world = if ($stage.StartsWith('INTRO_')) { 'REEFINTRO.ZEN' } else { 'REEFOUTRO.ZEN' }
        $checkpointIni = [regex]::Replace(
            $checkpointIni,
            $worldPattern,
            ('${1}' + $world)
        )
    }
    [System.IO.File]::WriteAllBytes($output, $encoding.GetBytes($checkpointIni))
    $testOutput = Join-Path $Destination ("TheReef_test_{0}.ini" -f $stage.ToLowerInvariant())
    $testIni = [regex]::Replace($checkpointIni, $worldPattern, '${1}TESTREEFCOAST.ZEN')
    [System.IO.File]::WriteAllBytes($testOutput, $encoding.GetBytes($testIni))
}
Write-Host "Copied TheReef.ini and TheReef_Trailer.ini and generated $($stages.Count * 2 + 2) debug INIs in $Destination"
