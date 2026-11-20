[CmdletBinding()]
param(
    [string]$GothicData = 'C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data',
    [string]$SpeechSource = 'G:\My Drive\Gothic\TheReef\SPEECH_THEREEF',
    [string]$SoundsSource = 'G:\My Drive\Gothic\TheReef\SOUNDS_THEREEF',
    [switch]$ScriptsOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$projectData = Join-Path $repoRoot 'Gothic\_work\data'
$GothicData = (Get-Item -LiteralPath $GothicData).FullName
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
            Type = 'SymbolicLink'
        }
        @{
            Path = Join-Path $GothicData 'Sound\SOUNDS_THEREEF'
            Target = $SoundsSource
            Type = 'SymbolicLink'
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
        if ($link.Path -eq $spacerSfxPath -and $existing.PSIsContainer -and
            -not ($existing.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
            $link.BackupPath = "$spacerSfxPath.$([guid]::NewGuid()).bak"
        } elseif (-not $existing.PSIsContainer -or $existing.LinkType -notin @('Junction', 'SymbolicLink')) {
            throw "Cannot replace '$($link.Path)' because it is a regular path or an unsupported reparse point."
        }
        if ($existing.LinkType -eq $link.Type -and [string]$existing.Target -eq $link.Target) {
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
