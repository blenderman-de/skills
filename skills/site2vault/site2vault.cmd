@echo off
REM site2vault: Kundenseite als Markdown-Ordner ablegen
REM
REM   site2vault https://kunde.de kunde-mueller list
REM   site2vault https://kunde.de kunde-mueller use
REM   site2vault https://kunde.de kunde-mueller obscura

setlocal
REM Konsole auf UTF-8, sonst zerlegt es Umlaute in der Ausgabe
chcp 65001 >nul 2>&1

set "SCRIPT=%~dp0site2vault.ps1"

if not exist "%SCRIPT%" (
  echo Fehler: site2vault.ps1 liegt nicht neben dieser Datei.
  goto :eof
)
if "%~1"=="" goto :usage
if "%~2"=="" goto :usage

set "MODE=%~3"
if "%MODE%"=="" set "MODE="

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Site "%~1" -Out "%~2" -Mode "%MODE%"
goto :eof

:usage
echo.
echo   site2vault ^<url^> ^<ordner^> [list^|use^|obscura^|use-obscura]
echo.
echo   list          nur die URL-Liste erzeugen, noch nicht crawlen
echo   use           vorhandene urls.txt verwenden (nach deiner Auswahl)
echo   obscura       Obscura statt Defuddle, fuer JavaScript-Seiten
echo   use-obscura   beides kombiniert
echo.
