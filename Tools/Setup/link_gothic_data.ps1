[CmdletBinding()]
param(
    [string]$GothicData,
    [string]$SpeechSource = 'G:\My Drive\Gothic\TheReef\SPEECH_THEREEF',
    [string]$SoundsSource = 'G:\My Drive\Gothic\TheReef\SOUNDS_THEREEF',
    [switch]$ScriptsOnly,
    [switch]$Yes
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$projectData = Join-Path $repoRoot 'Gothic\_work\data'
if (!$GothicData) {
    $GothicData = Join-Path (& "$PSScriptRoot/resolve_gothic_root.ps1") '_work/data'
}
$GothicData = (Get-Item -LiteralPath $GothicData).FullName
$scriptsPath = Join-Path $GothicData 'Scripts'
Write-Host "Gothic data: $GothicData"
$spacerSfxPath = Join-Path $projectData 'Scripts\Systen'

$relativePaths = @('Scripts')
if (-not $ScriptsOnly) {
    $relativePaths += 'Meshes\TheReef', 'Textures\TheReef', 'Worlds\TheReef', 'Anims\TheReef'
}

$links = @(
    # Gothic 1's editor host requests systen\sfx when reparsing sound scripts.
    @{
        Path = $spacerSfxPath
        Target = Join-Path $projectData 'Scripts\System'
        Type = 'Junction'
    }
    foreach ($relativePath in $relativePaths) {
        @{
            Path = Join-Path $GothicData $relativePath
            Target = Join-Path $projectData $relativePath
            Type = 'Junction'
        }
    }
    if (-not $ScriptsOnly) {
        @{
            Path = Join-Path $GothicData 'Sound\SPEECH_THEREEF'
            Target = $SpeechSource
            Type = if ($SpeechSource -match '^[A-Za-z]:[\\/]') { 'Junction' } else { 'SymbolicLink' }
            KeepSymbolicLink = $true
        }
        @{
            Path = Join-Path $GothicData 'Sound\SOUNDS_THEREEF'
            Target = $SoundsSource
            Type = if ($SoundsSource -match '^[A-Za-z]:[\\/]') { 'Junction' } else { 'SymbolicLink' }
            KeepSymbolicLink = $true
        }
    }

)

# Validate all destinations before replacing any links.
$pending = foreach ($link in $links) {
    try {
        $existing = Get-Item -LiteralPath $link.Path -Force
    } catch [System.Management.Automation.ItemNotFoundException] {
        $existing = $null
    }

    if ($existing) {
        if ($link.Path -in @($spacerSfxPath, $scriptsPath) -and $existing.PSIsContainer -and
            -not ($existing.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
            $link.BackupPath = "$($link.Path).$([guid]::NewGuid()).bak"
        } elseif (-not $existing.PSIsContainer -or $existing.LinkType -notin @('Junction', 'SymbolicLink')) {
            throw "Cannot replace '$($link.Path)' because it is a regular path or an unsupported reparse point."
        }
        $sameType = $existing.LinkType -eq $link.Type
        $keepSymbolicLink = $link.ContainsKey('KeepSymbolicLink') -and $existing.LinkType -eq 'SymbolicLink'
        if (($sameType -or $keepSymbolicLink) -and [string]$existing.Target -eq $link.Target) {
            Write-Host "Already linked: $($link.Path) -> $($link.Target)"
            continue
        }
    }

    if (-not (Test-Path -LiteralPath $link.Target -PathType Container)) {
        throw "Link target directory is missing: '$($link.Target)'"
    }
    $link.Existing = $existing
    $link
}

$scriptsBackup = $pending | Where-Object { $_.Path -eq $scriptsPath -and $_.ContainsKey('BackupPath') }
if ($scriptsBackup) {
    Write-Host "Preserve $scriptsPath as $($scriptsBackup.BackupPath)"
    if (!$Yes -and (Read-Host 'Replace the original Scripts directory with a junction? [Y/n]') -notin @('', 'y', 'yes')) {
        throw 'Linking cancelled.'
    }
}

# Prepare the directories for generated DAT and OutputUnits files in a fresh worktree.
foreach ($relativePath in @('Scripts\_compiled', 'Scripts\Content\Cutscene')) {
    [System.IO.Directory]::CreateDirectory((Join-Path $projectData $relativePath)) | Out-Null
}

foreach ($link in $pending) {
    $parent = Split-Path -LiteralPath $link.Path
    [System.IO.Directory]::CreateDirectory($parent) | Out-Null
    # Create the replacement first so a creation error leaves the old link intact.
    $newPath = if ($link.Existing) { Join-Path $parent ('.reef-link-' + [guid]::NewGuid()) } else { $link.Path }
    if ($link.Type -eq 'SymbolicLink') {
        cmd.exe /d /c "mklink /D `"$newPath`" `"$($link.Target)`""
        if ($LASTEXITCODE -ne 0) {
            throw "mklink failed for '$($link.Path)' with exit code $LASTEXITCODE."
        }
    } else {
        New-Item -ItemType Junction -Path $newPath -Target $link.Target | Out-Null
    }
    if ($link.Existing) {
        try {
            if ($link.ContainsKey('BackupPath')) {
                [System.IO.Directory]::Move($link.Path, $link.BackupPath)
            } else {
                Write-Host "Previous target: $($link.Path) -> $($link.Existing.Target)"
                # Non-recursive deletion removes the directory link itself on Windows.
                [System.IO.Directory]::Delete($link.Path, $false)
            }
            [System.IO.Directory]::Move($newPath, $link.Path)
        } catch {
            if ($link.ContainsKey('BackupPath') -and [System.IO.Directory]::Exists($link.BackupPath)) {
                [System.IO.Directory]::Move($link.BackupPath, $link.Path)
            }
            [System.IO.Directory]::Delete($newPath, $false)
            throw
        }
        if ($link.ContainsKey('BackupPath')) {
            Write-Host "Preserved previous directory: $($link.BackupPath)"
        }
    }
    Write-Host "Linked: $($link.Path) -> $($link.Target)"
}
