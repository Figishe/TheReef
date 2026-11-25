@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..\..\..\..") do set "REPO_ROOT=%%~fI"

if not "%ALLOW_AGENT_GMBT_BUILD%"=="1" (
    echo Refusing to run GMBT from the agent helper by default.
    echo This flow calls "gmbt test --merge=scripts" in the configured Gothic _work\DATA directory.
    echo It may disturb the Scripts junction back into the repository.
    echo.
    echo If you really want this helper, run:
    echo   set ALLOW_AGENT_GMBT_BUILD=1
    echo   .agents\skills\scripting-missions-and-dialogues\scripts\build-ou.bat
    exit /b 2
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%REPO_ROOT%\Tools\Setup\gothic_task.ps1" -Action BuildOu -Gmbt gmbt
exit /b %errorlevel%
