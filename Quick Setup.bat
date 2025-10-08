@echo off
echo Local Server Quick Setup
echo =======================
echo.
echo Choose an option:
echo 1. Show setup information
echo 2. Copy from XAMPP (if installed)
echo 3. Show download links
echo 4. Exit
echo.
set /p choice="Enter your choice (1-4): "

cd /d "%~dp0"

if "%choice%"=="1" (
    powershell.exe -ExecutionPolicy Bypass -File "QuickSetup.ps1" -ShowInfo
) else if "%choice%"=="2" (
    powershell.exe -ExecutionPolicy Bypass -File "QuickSetup.ps1" -CopyFromXAMPP
) else if "%choice%"=="3" (
    powershell.exe -ExecutionPolicy Bypass -File "QuickSetup.ps1" -DownloadPortable
) else if "%choice%"=="4" (
    exit
) else (
    echo Invalid choice. Please try again.
    pause
    goto :eof
)

echo.
echo Setup complete! You can now run "Start Control Panel.bat"
pause