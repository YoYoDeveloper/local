@echo off
cd /d "%~dp0"
powershell.exe -ExecutionPolicy Bypass -File "Launcher.ps1"
pause