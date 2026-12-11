@echo off
rem Supprime Discord Phoenix (dossier discord-phoenix et ses raccourcis)
rem et remet le Discord officiel au demarrage de Windows.
setlocal
cd /d "%~dp0"
title Restaurer le Discord officiel

set "UPDATE=%LOCALAPPDATA%\Discord\Update.exe"
if not exist "%UPDATE%" (echo Discord officiel introuvable : installe-le depuis discord.com puis relance ce script. & goto :fail)

echo Ce script va :
echo  - fermer Discord Phoenix et supprimer le dossier %~dp0discord-phoenix
echo  - supprimer les raccourcis "Discord Phoenix" du bureau, du menu Demarrer et du demarrage auto
echo  - remettre le Discord officiel au demarrage de Windows et le lancer
echo Les donnees de compte de Phoenix et ce depot ne sont pas supprimes.
echo.
choice /M "Continuer"
if errorlevel 2 goto :end

taskkill /IM DiscordDevelopment.exe /T /F >nul 2>&1 && timeout /t 3 /nobreak >nul

powershell -NoProfile -Command "foreach ($f in 'Desktop','Programs','Startup') { $p = Join-Path ([Environment]::GetFolderPath($f)) 'Discord Phoenix.lnk'; if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p; Write-Host ('Supprime : ' + $p) } }"

if not exist "%~dp0discord-phoenix" goto :startup
rmdir /s /q "%~dp0discord-phoenix"
if exist "%~dp0discord-phoenix" (echo Impossible de supprimer discord-phoenix : un fichier est encore ouvert. & goto :fail)
echo Supprime : %~dp0discord-phoenix

:startup
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v Discord /t REG_SZ /d "\"%UPDATE%\" --processStart Discord.exe" /f >nul || goto :fail
powershell -NoProfile -Command "$f = Join-Path $env:APPDATA 'discord\settings.json'; if (Test-Path -LiteralPath $f) { $t = [IO.File]::ReadAllText($f); $u = $t -replace '\"OPEN_ON_STARTUP\"\s*:\s*false', '\"OPEN_ON_STARTUP\": true'; if ($u -ne $t) { [IO.File]::WriteAllText($f, $u) } }"
echo Demarrage automatique du Discord officiel retabli.

start "" "%UPDATE%" --processStart Discord.exe
echo Discord officiel lance.

:end
endlocal
exit /b 0

:fail
echo.
echo Echec.
pause
endlocal
exit /b 1
