[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$sourceDirectory = Join-Path $repoRoot 'Tools\GMBT'
$cacheDirectory = Join-Path $repoRoot 'tmp\gmbt'
$project = Join-Path $sourceDirectory 'src\gmbt\gmbt.csproj'
$executable = Join-Path $sourceDirectory 'src\gmbt\bin\Release\GMBT.exe'
$stamp = Join-Path $cacheDirectory 'built-inputs'

if (-not (Test-Path -LiteralPath $project -PathType Leaf)) {
    throw "GMBT sources are missing. Populate Tools/GMBT before running this task. Expected '$project'."
}

New-Item -ItemType Directory -Path $cacheDirectory -Force | Out-Null
try {
    $buildLock = [IO.File]::Open((Join-Path $cacheDirectory 'build.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
} catch [IO.IOException] {
    throw "Could not lock the GMBT cache at '$cacheDirectory'. $($_.Exception.Message)"
}

try {
    $inputDirectories = @(
        Join-Path $sourceDirectory 'src'
        Join-Path $sourceDirectory 'lang'
    ) | Where-Object { Test-Path -LiteralPath $_ -PathType Container }
    $inputFiles = Get-ChildItem -LiteralPath $inputDirectories -Recurse -File |
        Where-Object { $_.FullName.Substring($sourceDirectory.Length) -notmatch '\\(bin|obj)\\' } |
        Sort-Object FullName
    $inputHashes = foreach ($file in $inputFiles) {
        $relativePath = $file.FullName.Substring($sourceDirectory.Length + 1)
        $hash = Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256
        "$($hash.Hash) $relativePath"
    }
    $inputs = $inputHashes -join "`n"

    if ((Test-Path -LiteralPath $executable -PathType Leaf) -and
        (Test-Path -LiteralPath $stamp -PathType Leaf) -and (Get-Content -LiteralPath $stamp -Raw) -ceq $inputs) {
        Write-Host 'Using the existing GMBT build.'
        return
    }

    if (Test-Path -LiteralPath $stamp) {
        Remove-Item -LiteralPath $stamp
    }
    $toolchain = & (Join-Path $PSScriptRoot 'install_gmbt_toolchain.ps1') -CacheDirectory $cacheDirectory

    $packagesDirectory = Join-Path $sourceDirectory 'packages'
    foreach ($projectDirectory in @('src\gmbt', 'src\OutputUnitsUpdater')) {
        $packageList = Join-Path $sourceDirectory "$projectDirectory\packages.config"
        & $toolchain.NuGet restore $packageList -PackagesDirectory $packagesDirectory -Source $toolchain.NuGetSource -NonInteractive
        if ($LASTEXITCODE -ne 0) {
            throw "NuGet restore failed for '$packageList'."
        }
    }

    Write-Host 'Building GMBT from Tools/GMBT...'
    & $toolchain.Dotnet msbuild $project -nologo -t:Rebuild -p:Configuration=Release -p:Platform=AnyCPU "-p:TargetFrameworkRootPath=$($toolchain.FrameworkRoot)"
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $executable -PathType Leaf)) {
        throw "The GMBT build failed. Expected '$executable'."
    }
    Set-Content -LiteralPath $stamp -Value $inputs -Encoding UTF8 -NoNewline
} finally {
    $buildLock.Dispose()
}
