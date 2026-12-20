@echo off
setlocal
title Steam Game Installer Share
set "DEFAULT_STEAM=C:\Program Files (x86)\Steam"
set "SHARE_URL=https://raw.githubusercontent.com/VaseknervakCZ/Zamky-pro-Nastroj/main/shares/Q8524Y/Q8524Y.zip"
set "WORK_DIR=%TEMP%\SteamShare_Q8524Y"
set "ARCHIVE=%WORK_DIR%\Q8524Y.zip"
set "EXTRACT_DIR=%WORK_DIR%\files"

echo Steam share installer
echo Default Steam folder: %DEFAULT_STEAM%
set "STEAM_ROOT="
set /p "STEAM_ROOT=Steam folder (press Enter for default): "
if not defined STEAM_ROOT set "STEAM_ROOT=%DEFAULT_STEAM%"
set "STEAM_ROOT=%STEAM_ROOT:"=%"
if not exist "%STEAM_ROOT%\steam.exe" (
  echo Could not find steam.exe in "%STEAM_ROOT%".
  echo Enter the Steam installation folder, not the library folder.
  pause
  exit /b 1
)

where curl.exe >nul 2>nul
if errorlevel 1 (
  echo curl.exe is required. Use a current Windows 10 or Windows 11 installation.
  pause
  exit /b 1
)
where tar.exe >nul 2>nul
if errorlevel 1 (
  echo tar.exe is required to extract the package. Use a current Windows 10 or Windows 11 installation.
  pause
  exit /b 1
)

if not exist "%WORK_DIR%" mkdir "%WORK_DIR%"
if errorlevel 1 goto :prepare_failed
if not exist "%EXTRACT_DIR%" mkdir "%EXTRACT_DIR%"
if errorlevel 1 goto :prepare_failed

echo Downloading package...
curl.exe -fL --retry 2 -o "%ARCHIVE%" "%SHARE_URL%"
if errorlevel 1 goto :download_failed

echo Extracting package...
tar.exe -xf "%ARCHIVE%" -C "%EXTRACT_DIR%"
if errorlevel 1 goto :extract_failed

if exist "%EXTRACT_DIR%\config\stplug-in\*.lua" (
  if not exist "%STEAM_ROOT%\config\stplug-in" mkdir "%STEAM_ROOT%\config\stplug-in"
  if errorlevel 1 goto :copy_failed
  copy /Y "%EXTRACT_DIR%\config\stplug-in\*.lua" "%STEAM_ROOT%\config\stplug-in\" >nul
  if errorlevel 1 goto :copy_failed
)
if exist "%EXTRACT_DIR%\depotcache\*.manifest" (
  if not exist "%STEAM_ROOT%\depotcache" mkdir "%STEAM_ROOT%\depotcache"
  if errorlevel 1 goto :copy_failed
  copy /Y "%EXTRACT_DIR%\depotcache\*.manifest" "%STEAM_ROOT%\depotcache\" >nul
  if errorlevel 1 goto :copy_failed
)

echo Installation completed. Removing the temporary ZIP and extracted files...
rmdir /S /Q "%WORK_DIR%"
if exist "%WORK_DIR%" echo Temporary files could not be fully removed: "%WORK_DIR%"
echo Done. You can close this window.
pause
exit /b 0

:prepare_failed
echo Could not create the temporary working folder.
goto :failed
:download_failed
echo Package download failed. The share may have expired or the network may be unavailable.
goto :failed
:extract_failed
echo ZIP extraction failed. Temporary files were kept at "%WORK_DIR%".
goto :failed
:copy_failed
echo Copying files failed. If access was denied, run this installer as administrator.
echo Temporary files were kept at "%WORK_DIR%".
:failed
pause
exit /b 1
