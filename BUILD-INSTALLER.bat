@echo off
setlocal
cd /d "%~dp0"
title BloxLaunch - building installer
net session >nul 2>&1
if errorlevel 1 (
  echo Asking for administrator permission - needed so the installer tool can create links...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
set CSC_IDENTITY_AUTO_DISCOVERY=false
rmdir /s /q "%LOCALAPPDATA%\electron-builder\Cache\winCodeSign" >nul 2>&1
echo.
echo  === BloxLaunch one-click installer builder ===
echo.
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js not found. Installing it with winget...
  winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
  echo.
  echo Node.js was installed. Please CLOSE this window and double-click BUILD-INSTALLER.bat again.
  pause
  exit /b
)
echo Installing dependencies (a few minutes)...
call npm install || goto :fail
echo Building the installer...
call npm run dist || goto :fail
echo.
echo  DONE! Opening the installer folder...
start "" "release"
for %%f in (release\BloxLaunch-Setup-*.exe) do start "" "%%f"
pause
exit /b
:fail
echo.
echo  Something failed. Copy the red error text above and send it to Claude.
pause
exit /b 1
