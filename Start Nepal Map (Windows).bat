@echo off
setlocal EnableExtensions
title Nepal Map launcher

rem ---------- find the folder (this file's own location) ----------
set "ROOT=%~dp0"
if not exist "%ROOT%app\index.html" call :browse
if not exist "%ROOT%app\index.html" (
    echo.
    echo  Could not find the "app" folder, so nothing can be started.
    pause
    exit /b 1
)
cd /d "%ROOT%app"

set "PORT=8017"
set "URL=http://localhost:%PORT%/index.html"
set "PY="

rem ---------- first-run setup (runs once, then never again) ----------
if exist ".setup_done" goto start_server

echo.
echo  First run: setting things up. This only happens once.
echo.

call :find_python
if not defined PY (
    echo  Python is needed to serve the map. Trying to install it...
    where winget >nul 2>nul
    if not errorlevel 1 winget install -e --id Python.Python.3.12 --silent --accept-package-agreements --accept-source-agreements
    call :find_python
)
if not defined PY goto manual_fix

rem Optional: make the smaller data copies if they are missing and Node.js is installed.
if not exist "data\min\wards.geojson" (
    where node >nul 2>nul
    if not errorlevel 1 (
        echo  Creating faster data files...
        node --max-old-space-size=6000 tools\optimize_data.js
    )
)

echo ok> ".setup_done"
echo  Setup finished.
echo.

:start_server
if not defined PY call :find_python
if not defined PY goto manual_fix

rem Port 8017 is kept fixed on purpose: saved colours belong to this address.
netstat -ano | findstr /R /C:":%PORT% .*LISTENING" >nul
if errorlevel 1 (
    echo  Starting Nepal Map...
    start "Nepal Map server - close this window to stop" /min %PY% server.py %PORT%
    timeout /t 3 /nobreak >nul
) else (
    echo  Nepal Map is already running, opening it.
)

set "CHROME="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined CHROME if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined CHROME if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"

if defined CHROME (
    start "" "%CHROME%" "%URL%"
) else (
    start "" "%URL%"
)
exit /b 0

:manual_fix
echo.
echo  ------------------------------------------------------------
echo   Python could not be installed automatically.
echo.
where winget >nul 2>nul
if errorlevel 1 (
    echo   Install it from https://www.python.org/downloads/
    echo   ^(tick "Add python.exe to PATH"^), then run this file again.
    start "" "https://www.python.org/downloads/"
) else (
    echo winget install -e --id Python.Python.3.12| clip
    echo   The install command is now COPIED to your clipboard.
    echo.
    echo   1. Press Win + R, type  cmd  and press Enter
    echo   2. Right-click inside the black window to paste, press Enter
    echo   3. Wait until it finishes, then run THIS file again
)
echo  ------------------------------------------------------------
pause
exit /b 1

:browse
echo  Please select the Nepal Map folder (the one that contains "app")...
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description='Select the NepalMap folder (the one that contains the app folder)'; if($d.ShowDialog() -eq 'OK'){$d.SelectedPath}"`) do set "ROOT=%%P\"
exit /b 0

:find_python
set "PY="
py -3 --version >nul 2>nul
if not errorlevel 1 ( set "PY=py -3" & exit /b 0 )
python --version >nul 2>nul
if not errorlevel 1 ( set "PY=python" & exit /b 0 )
for /d %%D in ("%LocalAppData%\Programs\Python\Python3*") do (
    if exist "%%D\python.exe" set PY="%%D\python.exe"
)
exit /b 0
