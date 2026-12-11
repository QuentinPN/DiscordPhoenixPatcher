@echo off
rem Reconstruit Discord Phoenix (Windows x64) dans le dossier discord-phoenix,
rem la ou pointent les raccourcis du bureau, du menu Demarrer et du demarrage auto.
setlocal
cd /d "%~dp0"
title Rebuild Discord Phoenix

where node >nul 2>&1 || (echo Node.js introuvable. Installe Node.js 24 ou plus recent. & goto :fail)
where git >nul 2>&1 || (echo Git introuvable. & goto :fail)

tasklist /FI "IMAGENAME eq DiscordDevelopment.exe" | find /I "DiscordDevelopment.exe" >nul || goto :update
echo Discord Phoenix est ouvert : il doit etre ferme pour etre remplace.
choice /M "Fermer Discord Phoenix maintenant"
if errorlevel 2 goto :fail
taskkill /IM DiscordDevelopment.exe /T /F >nul
timeout /t 3 /nobreak >nul

:update
git remote get-url upstream >nul 2>&1 || git remote add upstream https://github.com/Vendicated/DiscordPhoenixPatcher.git
git fetch --quiet upstream || (echo Impossible de contacter GitHub. & goto :fail)
set "NEW=0"
for /f %%c in ('git rev-list --count HEAD..upstream/main') do set "NEW=%%c"
if "%NEW%"=="0" goto :build
echo.
echo %NEW% nouveaux commits chez Vendicated, NON audites :
git --no-pager log --oneline HEAD..upstream/main
echo.
choice /M "Integrer ces commits avant de reconstruire"
if errorlevel 2 goto :build
git merge --no-edit upstream/main || (echo Fusion impossible : resous le conflit puis relance. & goto :fail)

:build
set "TRIES=0"
:retry
set /a TRIES+=1
node scripts\patchDesktop.ts --platform win --architecture x64 --output discord-phoenix --force && goto :ok
if %TRIES% geq 3 goto :fail
echo Echec, nouvel essai dans 5 secondes...
timeout /t 5 /nobreak >nul
goto :retry

:ok
echo.
echo Discord Phoenix reconstruit dans %~dp0discord-phoenix
choice /M "Lancer Discord Phoenix"
if errorlevel 2 goto :end
start "" "%~dp0discord-phoenix\DiscordDevelopment.exe"
:end
endlocal
exit /b 0

:fail
echo.
echo Echec.
pause
endlocal
exit /b 1
