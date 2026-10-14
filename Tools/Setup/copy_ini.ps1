[CmdletBinding()]
param(
    [string]$Destination = "C:\Program Files (x86)\Steam\steamapps\common\Gothic\system"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$sourceIni = Join-Path $repoRoot "Gothic/system/TheReef.ini"
$storyDebug = Join-Path $repoRoot "Gothic/_work/data/Scripts/Content/TheReef/StoryDebug.d"

# A one-byte encoding preserves the original INI bytes, including CP1251 text.
# Only ASCII script identifiers and INI section names are interpreted here.
$encoding = [System.Text.Encoding]::GetEncoding(28591)
$ini = $encoding.GetString([System.IO.File]::ReadAllBytes($sourceIni))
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

$worldPattern = '(?mi)^(world[ \t]*=[ \t]*TheReef\\)REEFINTRO\.zen([ \t]*\r?$)'
if ([regex]::Matches($ini, $worldPattern).Count -ne 1) {
    throw "Expected exactly one world=TheReef\REEFINTRO.zen entry in $sourceIni"
}
$debugIni = [regex]::Replace($ini, $worldPattern, '${1}REEFCOAST.ZEN${2}')

$forceParamsPattern = 'force_parameters='
$debugIni = [regex]::Replace($debugIni, $forceParamsPattern, 'force_parameters=-DEVMODE')

$sections = [regex]::Matches(
    $debugIni,
    '(?mi)^\[THEREEF_DEBUG\][ \t]*\r?\n.*?(?=^\[|\z)',
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)
if ($sections.Count -ne 1) {
    throw "Expected exactly one [THEREEF_DEBUG] section in $sourceIni"
}
$section = $sections[0]
$newline = if ($ini.Contains("`r`n")) { "`r`n" } else { "`n" }
$prefix = $debugIni.Substring(0, $section.Index)
$suffix = $debugIni.Substring($section.Index + $section.Length)

New-Item -ItemType Directory -Path $Destination -Force | Out-Null
Copy-Item -LiteralPath $sourceIni -Destination (Join-Path $Destination "TheReef.ini") -Force
foreach ($stage in $stages) {
    $debugSection = "[THEREEF_DEBUG]${newline}DbgStorySkipStage=$stage${newline}LogOnscreenEnabled=1${newline}${newline}"
    $output = Join-Path $Destination ("TheReef_{0}.ini" -f $stage.ToLowerInvariant())
    [System.IO.File]::WriteAllBytes($output, $encoding.GetBytes($prefix + $debugSection + $suffix))
}
Write-Host "Copied TheReef.ini and generated $($stages.Count) checkpoint INIs in $Destination"
