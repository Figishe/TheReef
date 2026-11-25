[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$CacheDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$sdkChannel = '10.0'
$nugetVersion = '6.14.0'
$referenceVersion = '1.0.3'
$referencePackage = 'Microsoft.NETFramework.ReferenceAssemblies.net47'
$nugetSource = 'https://api.nuget.org/v3/index.json'

$sdkDirectory = Join-Path $CacheDirectory "dotnet-$sdkChannel"
$dotnet = Join-Path $sdkDirectory 'dotnet.exe'
$nuget = Join-Path $CacheDirectory "nuget-$nugetVersion.exe"
$frameworkRoot = Join-Path $CacheDirectory "$referencePackage.$referenceVersion\build"
$frameworkList = Join-Path $frameworkRoot '.NETFramework\v4.7\RedistList\FrameworkList.xml'

New-Item -ItemType Directory -Path $CacheDirectory -Force | Out-Null
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

if (-not (Test-Path -LiteralPath $dotnet -PathType Leaf)) {
    Write-Host "Installing portable .NET SDK $sdkChannel..."
    $staging = Join-Path $CacheDirectory "dotnet-install-$([guid]::NewGuid())"
    New-Item -ItemType Directory -Path $staging | Out-Null
    try {
        $installer = Join-Path $staging 'dotnet-install.ps1'
        $stagedSdk = Join-Path $staging 'sdk'
        Invoke-WebRequest -UseBasicParsing -Uri 'https://dot.net/v1/dotnet-install.ps1' -OutFile $installer
        & $installer -Channel $sdkChannel -InstallDir $stagedSdk -NoPath | Out-Host
        if (-not (Test-Path -LiteralPath (Join-Path $stagedSdk 'dotnet.exe') -PathType Leaf)) {
            throw 'The .NET SDK installer did not produce dotnet.exe.'
        }
        Move-Item -LiteralPath $stagedSdk -Destination $sdkDirectory
    } finally {
        Remove-Item -LiteralPath $staging -Recurse -Force
    }
}

if (-not (Test-Path -LiteralPath $nuget -PathType Leaf)) {
    Write-Host "Downloading NuGet CLI $nugetVersion..."
    $download = "$nuget.download"
    Invoke-WebRequest -UseBasicParsing -Uri "https://dist.nuget.org/win-x86-commandline/v$nugetVersion/nuget.exe" -OutFile $download
    Move-Item -LiteralPath $download -Destination $nuget
}

if (-not (Test-Path -LiteralPath $frameworkList -PathType Leaf)) {
    Write-Host 'Installing .NET Framework 4.7 reference assemblies...'
    & $nuget install $referencePackage -Version $referenceVersion -OutputDirectory $CacheDirectory -Source $nugetSource -NonInteractive | Out-Host
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $frameworkList -PathType Leaf)) {
        throw 'Could not install the .NET Framework 4.7 reference assemblies.'
    }
}

[pscustomobject]@{
    Dotnet = $dotnet
    NuGet = $nuget
    NuGetSource = $nugetSource
    FrameworkRoot = $frameworkRoot
}
