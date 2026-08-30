[CmdletBinding()]
param(
    [string]$GothicRoot = "C:\Program Files (x86)\Steam\steamapps\common\Gothic",
    [string]$GmdkRoot,
    [switch]$ManualZtex
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Require-File {
    param([string]$Path, [string]$Description)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "$Description was not found: $Path"
    }
}

function Invoke-GothicZtexButton {
    param([System.Diagnostics.Process]$Process)

    Add-Type -AssemblyName UIAutomationClient
    Add-Type -AssemblyName UIAutomationTypes
    $deadline = [DateTime]::UtcNow.AddSeconds(20)
    do {
        if ($Process.HasExited) {
            throw "GothicZTEX exited before its main window appeared."
        }
        Start-Sleep -Milliseconds 250
        $Process.Refresh()
    } while (($Process.MainWindowHandle -eq 0) -and ([DateTime]::UtcNow -lt $deadline))

    if ($Process.MainWindowHandle -eq 0) {
        throw "GothicZTEX main window was not found within 20 seconds."
    }

    $window = [System.Windows.Automation.AutomationElement]::FromHandle([IntPtr]$Process.MainWindowHandle)
    $buttonCondition = [System.Windows.Automation.PropertyCondition]::new(
        [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
        [System.Windows.Automation.ControlType]::Button
    )
    $buttons = $window.FindAll([System.Windows.Automation.TreeScope]::Descendants, $buttonCondition)

    $doItButton = $null
    foreach ($button in $buttons) {
        $name = $button.Current.Name.Trim()
        if ($name -match "^\s*(?i:do\s*it)\s*!?\s*$") {
            $doItButton = $button
            break
        }
    }
    if ($null -eq $doItButton) {
        throw "The GothicZTEX 'DO IT' button was not found."
    }

    $invokePattern = $doItButton.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
    $invokePattern.Invoke()
}

$gothicRootPath = [IO.Path]::GetFullPath($GothicRoot)
if (-not (Test-Path -LiteralPath $gothicRootPath -PathType Container)) {
    throw "Gothic root does not exist: $gothicRootPath"
}

if ($GmdkRoot) {
    $gmdkRootPath = [IO.Path]::GetFullPath($GmdkRoot)
    if (-not (Test-Path -LiteralPath $gmdkRootPath -PathType Container)) {
        throw "GMDK root does not exist: $gmdkRootPath"
    }

    $installedToolsRoot = Join-Path $gothicRootPath "tools"
    foreach ($toolName in @("GothicVDFS", "GothicZTEX")) {
        $toolSource = Join-Path $gmdkRootPath ("tools\" + $toolName)
        $toolDestination = Join-Path $installedToolsRoot $toolName
        if (-not (Test-Path -LiteralPath $toolSource -PathType Container)) {
            throw "GMDK tool directory was not found: $toolSource"
        }
        Write-Host "Copying $toolSource into $toolDestination ..."
        New-Item -ItemType Directory -Path $toolDestination -Force | Out-Null
        Copy-Item -Path (Join-Path $toolSource "*") -Destination $toolDestination -Recurse -Force
    }
}

$vdfsExe = Join-Path $gothicRootPath "tools\GothicVDFS\GothicVDFS.exe"
$ztexTools = Join-Path $gothicRootPath "tools\GothicZTEX"
$ztexSourceExe = Join-Path $ztexTools "GothicZTEX.exe"
$ztexSourceIni = Join-Path $ztexTools "GothicZTEX.ini"
$texturesDirectory = Join-Path $gothicRootPath "_work\data\Textures"
Require-File $vdfsExe "GothicVDFS from GMDK"
Require-File $ztexSourceExe "GothicZTEX from GMDK"
Require-File $ztexSourceIni "GothicZTEX configuration from GMDK"

$volumes = @(
    @{ Name = "Fonts.vdf"; Required = $false },
    @{ Name = "Textures.vdf"; Required = $true },
    @{ Name = "Textures_Patch.vdf"; Required = $false }
)
foreach ($volume in $volumes) {
    $archive = Join-Path $gothicRootPath ("Data\" + $volume.Name)
    if (-not (Test-Path -LiteralPath $archive -PathType Leaf)) {
        if ($volume.Required) {
            throw "Required VDF volume was not found: $archive"
        }
        Write-Warning "Optional VDF volume is absent and will be skipped: $archive"
        continue
    }

    Write-Host "Extracting $archive into $gothicRootPath ..."
    & $vdfsExe /X $archive $gothicRootPath
    if ($LASTEXITCODE -ne 0) {
        throw "GothicVDFS failed to extract $archive (exit code $LASTEXITCODE)."
    }
}

New-Item -ItemType Directory -Path $texturesDirectory -Force | Out-Null
$ztexExe = Join-Path $texturesDirectory "GothicZTEX.exe"
$ztexIni = Join-Path $texturesDirectory "GothicZTEX.ini"
Copy-Item -LiteralPath $ztexSourceExe -Destination $ztexExe -Force
Copy-Item -LiteralPath $ztexSourceIni -Destination $ztexIni -Force
$tgaCountBefore = @(Get-ChildItem -LiteralPath $texturesDirectory -Recurse -File -Filter "*.tga" -ErrorAction SilentlyContinue).Count

Write-Host "Starting GothicZTEX in $texturesDirectory ..."
$ztexProcess = Start-Process -FilePath $ztexExe -WorkingDirectory $texturesDirectory -PassThru
if (-not $ManualZtex) {
    try {
        Invoke-GothicZtexButton $ztexProcess
        Write-Host "Invoked the GothicZTEX 'DO IT' button automatically."
    }
    catch {
        Write-Warning $_.Exception.Message
        Write-Host "GothicZTEX remains open. Press 'DO IT' manually to continue."
    }
}
else {
    Write-Host "Press 'DO IT' in GothicZTEX to start the conversion."
}

$ztexProcess.WaitForExit()
if ($ztexProcess.ExitCode -ne 0) {
    throw "GothicZTEX exited with code $($ztexProcess.ExitCode)."
}
$tgaCountAfter = @(Get-ChildItem -LiteralPath $texturesDirectory -Recurse -File -Filter "*.tga" -ErrorAction SilentlyContinue).Count
if ($tgaCountAfter -eq 0) {
    throw "GothicZTEX finished, but no TGA files were found under $texturesDirectory."
}
Write-Host "GMDK texture setup complete: $tgaCountAfter TGA files found ($tgaCountBefore before conversion)."
