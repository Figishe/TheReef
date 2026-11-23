[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('CopyIcon', 'CopyGmbtConfig', 'AuditTts', 'BuildOu', 'RunStarter')]
    [string]$Action,
    [string]$Gmbt
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path "$PSScriptRoot/../..").Path
$game = & "$PSScriptRoot/resolve_gothic_root.ps1"
$data = Join-Path $game '_work/data'
$system = Join-Path $game 'System'
Write-Host "Gothic: $game"

switch ($Action) {
    'CopyIcon' {
        Copy-Item -LiteralPath "$repo/Gothic/system/TheReef.ico" -Destination $system -Force
    }
    'CopyGmbtConfig' {
        Copy-Item -LiteralPath "$repo/Gothic/_work/data/gmbt.yml" -Destination $data -Force
    }
    'AuditTts' {
        Push-Location -LiteralPath $repo
        try {
            & "$repo/Tools/TTS/.venv/Scripts/python.exe" -X utf8 "$repo/Tools/TTS/dialogue_sync.py" audit --fix-subtitles --script-encoding cp1251 --speech-dir "$data/Sound/SPEECH_THEREEF"
            exit $LASTEXITCODE
        } finally {
            Pop-Location
        }
    }
    'BuildOu' {
        $expectedScripts = (Get-Item -LiteralPath "$repo/Gothic/_work/data/Scripts").FullName
        $scriptsPath = Join-Path $data 'Scripts'
        $checkScripts = {
            $scripts = Get-Item -LiteralPath $scriptsPath
            if ($scripts.LinkType -ne 'Junction' -or [string]$scripts.Target -ne $expectedScripts) {
                throw "Expected $scriptsPath to be a junction to $expectedScripts. Current target: $($scripts.Target)"
            }
        }
        & $checkScripts
        Copy-Item -LiteralPath "$repo/Gothic/_work/data/gmbt.yml" -Destination $data -Force
        Copy-Item -LiteralPath "$expectedScripts/Content/Reef.src" -Destination "$expectedScripts/Content/Gothic.src" -Force
        if (!$Gmbt) {
            $Gmbt = "$repo/Tools/GMBT/src/gmbt/bin/Release/GMBT.exe"
        }
        Push-Location -LiteralPath $data
        try {
            & $Gmbt test --merge=scripts --noreparse --code-page=1251 --world=WORLD.ZEN --config=gmbt.yml
            $gmbtExit = $LASTEXITCODE
        } finally {
            Pop-Location
            & $checkScripts
        }
        exit $gmbtExit
    }
    'RunStarter' {
        $starter = Start-Process -FilePath "$system/GothicStarter_mod.exe" -ArgumentList '-game:TheReef.ini', '-parse' -WorkingDirectory $system -WindowStyle Normal -Wait -PassThru
        exit $starter.ExitCode
    }
}
