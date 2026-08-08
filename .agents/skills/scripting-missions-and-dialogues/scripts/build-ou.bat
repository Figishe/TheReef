@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..\..\..\..") do set "REPO_ROOT=%%~fI"
set "GOTHIC_DATA=C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data"
set "GOTHIC_DATA_UPPER=C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\DATA"

if not "%ALLOW_AGENT_GMBT_BUILD%"=="1" (
    echo Refusing to run GMBT from the agent helper by default.
    echo This flow calls "gmbt test --merge=scripts" in the Steam Gothic _work\DATA directory.
    echo It may disturb the Scripts junction back into the repository.
    echo.
    echo If you really want this helper, run:
    echo   set ALLOW_AGENT_GMBT_BUILD=1
    echo   .agents\skills\scripting-missions-and-dialogues\scripts\build-ou.bat
    exit /b 2
)

copy /Y "%REPO_ROOT%\Gothic\_work\data\gmbt.yml" "%GOTHIC_DATA%\"
if errorlevel 1 exit /b %errorlevel%

pushd "%REPO_ROOT%\Gothic\_work\DATA\Scripts\Content"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Copy-Item -Path 'Reef.src' -Destination 'Gothic.src' -Force"
if errorlevel 1 (
    popd
    exit /b %errorlevel%
)
popd

pushd "%GOTHIC_DATA_UPPER%"
gmbt test --merge=scripts --noreparse --world=WORLD.ZEN --config=gmbt.yml
set "GMBT_EXIT=%errorlevel%"
popd

exit /b %GMBT_EXIT%
