# Quick Setup Helper
# PowerShell script to help set up the local server environment

param(
    [Parameter(Mandatory=$false)]
    [switch]$CopyFromXAMPP,
    
    [Parameter(Mandatory=$false)]
    [switch]$DownloadPortable,
    
    [Parameter(Mandatory=$false)]
    [switch]$ShowInfo
)

Write-Host "Local Server Quick Setup Helper" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

# Check if bin folders exist
$binPath = Join-Path $PSScriptRoot "bin"
$folders = @("mariadb", "apache", "nginx", "php\7.4", "php\8.0", "php\8.1", "php\8.2", "php\8.3")

Write-Host "`nChecking folder structure..." -ForegroundColor Yellow
foreach ($folder in $folders) {
    $fullPath = Join-Path $binPath $folder
    $exists = Test-Path $fullPath
    $status = if ($exists) { "EXISTS" } else { "MISSING" }
    Write-Host "  $folder`: $status"
}

if ($ShowInfo) {
    Write-Host "`nExpected Folder Structure:" -ForegroundColor Cyan
    Write-Host "LOCAL SERVER\"
    Write-Host "├── bin\"
    Write-Host "│   ├── mariadb\       # Place MariaDB files here"
    Write-Host "│   ├── apache\        # Place Apache files here"
    Write-Host "│   ├── nginx\         # Place Nginx files here"
    Write-Host "│   └── php\"
    Write-Host "│       ├── 7.4\       # PHP 7.4 files"
    Write-Host "│       ├── 8.0\       # PHP 8.0 files"
    Write-Host "│       ├── 8.1\       # PHP 8.1 files"
    Write-Host "│       ├── 8.2\       # PHP 8.2 files"
    Write-Host "│       └── 8.3\       # PHP 8.3 files"
    Write-Host "└── (PowerShell scripts)"
}

if ($CopyFromXAMPP) {
    Write-Host "`nCopying from XAMPP installation..." -ForegroundColor Yellow
    
    $xamppPath = "C:\xampp"
    if (-not (Test-Path $xamppPath)) {
        Write-Host "XAMPP not found at $xamppPath" -ForegroundColor Red
        exit 1
    }
    
    try {
        # Copy MariaDB
        $mariaSource = Join-Path $xamppPath "mysql"
        $mariaDest = Join-Path $binPath "mariadb"
        if (Test-Path $mariaSource) {
            Write-Host "  Copying MariaDB..." -ForegroundColor Green
            if (-not (Test-Path $mariaDest)) { New-Item -Path $mariaDest -ItemType Directory -Force | Out-Null }
            Copy-Item "$mariaSource\*" -Destination $mariaDest -Recurse -Force
            Write-Host "  MariaDB copied successfully"
        }
        
        # Copy Apache
        $apacheSource = Join-Path $xamppPath "apache"
        $apacheDest = Join-Path $binPath "apache"
        if (Test-Path $apacheSource) {
            Write-Host "  Copying Apache..." -ForegroundColor Green
            if (-not (Test-Path $apacheDest)) { New-Item -Path $apacheDest -ItemType Directory -Force | Out-Null }
            Copy-Item "$apacheSource\*" -Destination $apacheDest -Recurse -Force
            Write-Host "  Apache copied successfully"
        }
        
        # Copy PHP
        $phpSource = Join-Path $xamppPath "php"
        $phpDest = Join-Path $binPath "php\8.2"  # Assume XAMPP has PHP 8.2
        if (Test-Path $phpSource) {
            Write-Host "  Copying PHP to version 8.2..." -ForegroundColor Green
            if (-not (Test-Path $phpDest)) { New-Item -Path $phpDest -ItemType Directory -Force | Out-Null }
            Copy-Item "$phpSource\*" -Destination $phpDest -Recurse -Force
            Write-Host "  PHP copied to version 8.2"
        }
        
        Write-Host "`nXAMPP files copied successfully!" -ForegroundColor Green
        Write-Host "You can now run the Control Panel to test the setup." -ForegroundColor Cyan
        
    } catch {
        Write-Host "Error copying files: $($_.Exception.Message)" -ForegroundColor Red
    }
}

if ($DownloadPortable) {
    Write-Host "`nDownload Information for Portable Versions:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "MariaDB Portable:"
    Write-Host "   URL: https://mariadb.org/download/"
    Write-Host "   Extract to: .\bin\mariadb\"
    Write-Host ""
    Write-Host "Apache Portable:"
    Write-Host "   URL: https://httpd.apache.org/download.cgi"
    Write-Host "   Look for: Win64 versions"
    Write-Host "   Extract to: .\bin\apache\"
    Write-Host ""
    Write-Host "Nginx Portable:"
    Write-Host "   URL: http://nginx.org/en/download.html"
    Write-Host "   Look for: nginx/Windows version"
    Write-Host "   Extract to: .\bin\nginx\"
    Write-Host ""
    Write-Host "PHP Portable (Multiple Versions):"
    Write-Host "   URL: https://windows.php.net/download/"
    Write-Host "   Download: Thread Safe versions"
    Write-Host "   Extract each to: .\bin\php\{version}\"
    Write-Host "   Example: PHP 8.2 to .\bin\php\8.2\"
    Write-Host ""
    Write-Host "Quick Setup Commands:"
    Write-Host "   1. Download and extract all files to correct folders"
    Write-Host "   2. Run: .\Launcher.ps1"
    Write-Host "   3. Click Configuration and Paths"
    Write-Host "   4. Click Test Paths to verify"
    Write-Host "   5. Use Control Panel to start services"
}

# Check for existing executables
Write-Host "`nChecking for key executables..." -ForegroundColor Yellow
$executables = @(
    @{ Path = "bin\mariadb\mysqld.exe"; Name = "MariaDB Server" },
    @{ Path = "bin\apache\httpd.exe"; Name = "Apache Server" },
    @{ Path = "bin\nginx\nginx.exe"; Name = "Nginx Server" },
    @{ Path = "bin\php\8.2\php.exe"; Name = "PHP 8.2" },
    @{ Path = "bin\php\8.1\php.exe"; Name = "PHP 8.1" }
)

foreach ($exe in $executables) {
    $fullPath = Join-Path $PSScriptRoot $exe.Path
    $exists = Test-Path $fullPath
    $status = if ($exists) { "FOUND" } else { "NOT FOUND" }
    Write-Host "  $($exe.Name): $status"
}

Write-Host "`nNext Steps:" -ForegroundColor Cyan
if ($CopyFromXAMPP) {
    Write-Host "  1. Run .\Launcher.ps1 to open the control panel"
    Write-Host "  2. Test your setup using the Control Panel"
} else {
    Write-Host "  1. Download and extract software to bin folders (see SETUP_GUIDE.md)"
    Write-Host "  2. Or run: .\QuickSetup.ps1 -CopyFromXAMPP (if you have XAMPP)"
    Write-Host "  3. Run: .\Launcher.ps1 to open the control panel"
}

Write-Host "`nFor detailed instructions, see: SETUP_GUIDE.md" -ForegroundColor Green