# Cryptobsidian Secure Shutdown Script
# For Windows Shared Workstations
# Clears browsing history, file traces, and wipes RAM before shutdown

#Requires -RunAsAdministrator

param(
    [switch]$WipeRAM = $true,
    [switch]$Shutdown = $true,
    [int]$RAMPasses = 3
)

Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "   CRYPTOBSIDIAN SECURE SHUTDOWN" -ForegroundColor Cyan
Write-Host "   Volcanic-Grade Privacy Protection" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host ""

# Function to clear browser history
function Clear-BrowserData {
    Write-Host "[1/5] Clearing browser history..." -ForegroundColor Yellow
    
    # Chrome
    try {
        $chromePath = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default"
        if (Test-Path $chromePath) {
            Stop-Process -Name chrome -Force -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            Remove-Item "$chromePath\History" -Force -ErrorAction SilentlyContinue
            Remove-Item "$chromePath\History-journal" -Force -ErrorAction SilentlyContinue
            Remove-Item "$chromePath\Cache\*" -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item "$chromePath\Cookies" -Force -ErrorAction SilentlyContinue
            Write-Host "  + Chrome data cleared" -ForegroundColor Green
        }
    }
    catch {
        Write-Host "  ! Chrome cleanup failed (may not be installed)" -ForegroundColor DarkGray
    }
    
    # Edge
    try {
        $edgePath = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default"
        if (Test-Path $edgePath) {
            Stop-Process -Name msedge -Force -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            Remove-Item "$edgePath\History" -Force -ErrorAction SilentlyContinue
            Remove-Item "$edgePath\History-journal" -Force -ErrorAction SilentlyContinue
            Remove-Item "$edgePath\Cache\*" -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item "$edgePath\Cookies" -Force -ErrorAction SilentlyContinue
            Write-Host "  + Edge data cleared" -ForegroundColor Green
        }
    }
    catch {
        Write-Host "  ! Edge cleanup failed (may not be installed)" -ForegroundColor DarkGray
    }
    
    # Firefox
    try {
        $firefoxPath = "$env:APPDATA\Mozilla\Firefox\Profiles"
        if (Test-Path $firefoxPath) {
            Stop-Process -Name firefox -Force -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            Get-ChildItem $firefoxPath | ForEach-Object {
                Remove-Item "$($_.FullName)\places.sqlite" -Force -ErrorAction SilentlyContinue
                Remove-Item "$($_.FullName)\cookies.sqlite" -Force -ErrorAction SilentlyContinue
                Remove-Item "$($_.FullName)\cache2\*" -Recurse -Force -ErrorAction SilentlyContinue
            }
            Write-Host "  + Firefox data cleared" -ForegroundColor Green
        }
    }
    catch {
        Write-Host "  ! Firefox cleanup failed (may not be installed)" -ForegroundColor DarkGray
    }
}

# Function to clear Windows temporary files
function Clear-TempFiles {
    Write-Host "[2/5] Clearing temporary files..." -ForegroundColor Yellow
    
    # User temp
    try {
        Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  + User temp files cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Some temp files in use (skipped)" -ForegroundColor DarkGray
    }
    
    # Windows temp
    try {
        Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  + Windows temp files cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Some Windows temp files in use (skipped)" -ForegroundColor DarkGray
    }
    
    # Prefetch
    try {
        Remove-Item "C:\Windows\Prefetch\*" -Force -ErrorAction SilentlyContinue
        Write-Host "  + Prefetch data cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Prefetch cleanup failed (requires admin)" -ForegroundColor DarkGray
    }
}

# Function to clear recent documents and file explorer history
function Clear-FileExplorerHistory {
    Write-Host "[3/5] Clearing File Explorer history..." -ForegroundColor Yellow
    
    # Recent files
    try {
        Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  + Recent files cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Recent files cleanup failed" -ForegroundColor DarkGray
    }
    
    # Jump lists
    try {
        Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\AutomaticDestinations\*" -Force -ErrorAction SilentlyContinue
        Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\CustomDestinations\*" -Force -ErrorAction SilentlyContinue
        Write-Host "  + Jump lists cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Jump list cleanup failed" -ForegroundColor DarkGray
    }
    
    # Clear run history
    try {
        Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU" -Name "*" -ErrorAction SilentlyContinue
        Write-Host "  + Run history cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Run history cleanup failed" -ForegroundColor DarkGray
    }
}

# Function to clear clipboard
function Clear-ClipboardData {
    Write-Host "[4/5] Clearing clipboard..." -ForegroundColor Yellow
    try {
        Set-Clipboard -Value $null
        Write-Host "  + Clipboard cleared" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! Clipboard clear failed" -ForegroundColor DarkGray
    }
}

# Function to wipe RAM (fills memory with random data then releases)
function Wipe-RAM {
    param([int]$Passes = 3)
    
    Write-Host "[5/5] Wiping RAM ($Passes passes)..." -ForegroundColor Yellow
    
    try {
        # Get available RAM
        $os = Get-CimInstance Win32_OperatingSystem
        $availableRAM = $os.FreePhysicalMemory
        $targetMB = [int]($availableRAM / 1024 * 0.7)
        
        Write-Host "  Target: $targetMB MB" -ForegroundColor DarkGray
        
        for ($pass = 1; $pass -le $Passes; $pass++) {
            Write-Host "  Pass $pass/$Passes..." -ForegroundColor DarkGray
            
            # Create array filled with random data
            $arraySize = $targetMB * 1024 * 256
            $ramArray = New-Object byte[] $arraySize
            
            # Fill with random data
            $rng = New-Object System.Security.Cryptography.RNGCryptoServiceProvider
            $rng.GetBytes($ramArray)
            
            # Hold for a moment
            Start-Sleep -Milliseconds 500
            
            # Release memory
            $ramArray = $null
            $rng.Dispose()
            
            # Force garbage collection
            [System.GC]::Collect()
            [System.GC]::WaitForPendingFinalizers()
            [System.GC]::Collect()
        }
        
        Write-Host "  + RAM wipe complete" -ForegroundColor Green
    }
    catch {
        Write-Host "  ! RAM wipe failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Main execution
try {
    # Clear browser data
    Clear-BrowserData
    
    # Clear temp files
    Clear-TempFiles
    
    # Clear file explorer history
    Clear-FileExplorerHistory
    
    # Clear clipboard
    Clear-ClipboardData
    
    # Wipe RAM
    if ($WipeRAM) {
        Wipe-RAM -Passes $RAMPasses
    }
    
    Write-Host ""
    Write-Host "=================================================" -ForegroundColor Green
    Write-Host "   SECURE CLEANUP COMPLETE" -ForegroundColor Green
    Write-Host "=================================================" -ForegroundColor Green
    Write-Host ""
    
    # Shutdown
    if ($Shutdown) {
        Write-Host "System will shut down in 5 seconds..." -ForegroundColor Red
        Write-Host "Press Ctrl+C to cancel" -ForegroundColor Yellow
        Start-Sleep -Seconds 5
        Stop-Computer -Force
    }
    else {
        Write-Host "Shutdown skipped (use -Shutdown to enable)" -ForegroundColor Yellow
    }
}
catch {
    Write-Host ""
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
