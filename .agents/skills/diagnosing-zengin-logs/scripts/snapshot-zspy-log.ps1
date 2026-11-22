[CmdletBinding()]
param(
    [Parameter()]
    [string]$SourcePath,

    [Parameter()]
    [string]$DestinationDirectory = (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) "..\..\tmp\zspy-crashes")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (!$SourcePath) {
    $resolver = Join-Path $PSScriptRoot '../../../../Tools/Setup/resolve_gothic_root.ps1'
    $SourcePath = Join-Path (& $resolver) 'System/zSPYdefault.log'
}
$source = Get-Item -LiteralPath $SourcePath
if ($source.PSIsContainer) {
    throw "zSpy log source is a directory: $SourcePath"
}

$destinationRoot = [System.IO.Path]::GetFullPath($DestinationDirectory)
[System.IO.Directory]::CreateDirectory($destinationRoot) | Out-Null

$capturedAtUtc = [DateTime]::UtcNow
$timestamp = $capturedAtUtc.ToString("yyyy-MM-dd_HH-mm-ss-fff")
$destinationPath = Join-Path $destinationRoot "zSPYdefault_$timestamp.log"

$inputStream = [System.IO.File]::Open(
    $source.FullName,
    [System.IO.FileMode]::Open,
    [System.IO.FileAccess]::Read,
    [System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete
)

try {
    $capturedBytes = $inputStream.Length
    $outputStream = [System.IO.File]::Open(
        $destinationPath,
        [System.IO.FileMode]::CreateNew,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::Read
    )

    try {
        $buffer = New-Object byte[] 65536
        $remaining = $capturedBytes
        while ($remaining -gt 0) {
            $requested = [Math]::Min($buffer.Length, $remaining)
            $read = $inputStream.Read($buffer, 0, $requested)
            if ($read -eq 0) {
                throw "The zSpy log became shorter while it was being copied."
            }
            $outputStream.Write($buffer, 0, $read)
            $remaining -= $read
        }
    }
    finally {
        $outputStream.Dispose()
    }
}
finally {
    $inputStream.Dispose()
}

$snapshot = Get-Item -LiteralPath $destinationPath
$hash = Get-FileHash -LiteralPath $snapshot.FullName -Algorithm SHA256

[PSCustomObject]@{
    SourcePath              = $source.FullName
    SourceLastWriteTimeUtc  = $source.LastWriteTimeUtc.ToString("o")
    CapturedAtUtc           = $capturedAtUtc.ToString("o")
    CapturedBytes           = $capturedBytes
    SnapshotPath            = $snapshot.FullName
    SnapshotSha256          = $hash.Hash
}
