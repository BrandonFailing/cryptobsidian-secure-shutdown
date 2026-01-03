@echo off
:: Cryptobsidian Secure Shutdown - Simple Installer
:: Installs to C:\SecureShutdown and creates desktop shortcut

echo ================================================
echo    CRYPTOBSIDIAN SECURE SHUTDOWN INSTALLER
echo ================================================
echo.

:: Check for admin rights
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: Please run as Administrator!
    echo Right-click this file and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

echo [1/3] Setting PowerShell execution policy...
powershell -Command "Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force" >nul 2>&1
echo Done!
echo.

echo [2/3] Installing script to C:\SecureShutdown...
if not exist "C:\SecureShutdown" mkdir "C:\SecureShutdown"
copy /Y SecureShutdown.ps1 "C:\SecureShutdown\SecureShutdown.ps1" >nul
echo Installed!
echo.

echo [3/3] Creating desktop shortcut...
powershell -Command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\Secure Shutdown.lnk'); $Shortcut.TargetPath = 'powershell.exe'; $Shortcut.Arguments = '-ExecutionPolicy Bypass -NoProfile -File \"C:\SecureShutdown\SecureShutdown.ps1\"'; $Shortcut.WorkingDirectory = 'C:\SecureShutdown'; $Shortcut.IconLocation = 'shell32.dll,27'; $Shortcut.Description = 'Cryptobsidian Secure Shutdown'; $Shortcut.Save()"
echo Shortcut created!
echo.

echo ================================================
echo    ONE MORE STEP (Do this once):
echo ================================================
echo.
echo 1. RIGHT-CLICK the "Secure Shutdown" icon on desktop
echo 2. Click "Properties"
echo 3. Click "Advanced" button (bottom right)
echo 4. CHECK the box "Run as administrator"
echo 5. Click OK, OK
echo.
echo ================================================
echo    INSTALLATION COMPLETE!
echo ================================================
echo.
echo Double-click "Secure Shutdown" on desktop to use
echo.
echo TEST MODE (no shutdown):
echo   Open PowerShell as Admin:
echo   C:\SecureShutdown\SecureShutdown.ps1 -Shutdown:$false
echo.
pause
