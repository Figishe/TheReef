@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..\..\..\..") do set "REPO_ROOT=%%~fI"
set "GOTHIC_DATA=C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data"
set "GOTHIC_DATA_UPPER=C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\DATA"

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
