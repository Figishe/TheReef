[CmdletBinding()]
param(
    [string]$RepositoryRoot = (Join-Path $PSScriptRoot '../..'),
    [string]$GothicRoot
)
$ErrorActionPreference = 'Stop'
if (!$GothicRoot) {
    $enabled = git -C $RepositoryRoot config --local --type=bool --get extensions.worktreeConfig
    if ($LASTEXITCODE -ne 0 -or $enabled -ne 'true') {
        throw 'Enable per-worktree configuration with: git config --local extensions.worktreeConfig true'
    }
    $GothicRoot = git -C $RepositoryRoot config --worktree --get thereef.gothicRoot
    if ($LASTEXITCODE -ne 0 -or !$GothicRoot) {
        throw "Set the game directory with: git config --worktree thereef.gothicRoot 'C:/Games/Gothic'"
    }
}
if ($GothicRoot -notmatch '^(?:[A-Za-z]:[\\/]|\\\\)') {
    throw "Expected an absolute Gothic directory: $GothicRoot"
}
$directory = Get-Item -LiteralPath $GothicRoot
if (!$directory.PSIsContainer -or !(Test-Path -LiteralPath (Join-Path $directory.FullName 'System/Gothic.exe') -PathType Leaf)) {
    throw "System/Gothic.exe was not found in $GothicRoot"
}
$directory.FullName
