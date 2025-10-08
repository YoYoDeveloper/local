# Local Server Installer and Service Manager
# PowerShell script to help install and configure MariaDB, Apache, Nginx, and PHP

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("MariaDB", "Apache", "Nginx", "PHP", "All")]
    [string]$Component = "All",
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("Install", "Uninstall", "Register", "Unregister")]
    [string]$Action = "Install"
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Check if running as administrator
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-Administrator)) {
    [System.Windows.Forms.MessageBox]::Show("This script requires administrator privileges. Please run as administrator.", "Administrator Required", "OK", "Warning")
    exit 1
}

# Load configuration
$configFile = Join-Path $PSScriptRoot "config.json"
$config = @{
    MariaDBPath = ".\bin\mariadb"
    ApachePath = ".\bin\apache"
    NginxPath = ".\bin\nginx"
    PHPBasePath = ".\bin\php"
    PHPVersions = @("7.4", "8.0", "8.1", "8.2", "8.3")
    CurrentPHPVersion = "8.2"
    CurrentWebServer = "none"
}

# Function to resolve relative paths
function Resolve-LocalPath {
    param($Path)
    if ([System.IO.Path]::IsPathRooted($Path)) {
        return $Path
    } else {
        return Join-Path $PSScriptRoot $Path
    }
}

if (Test-Path $configFile) {
    $loadedConfig = Get-Content $configFile | ConvertFrom-Json
    foreach ($key in $loadedConfig.PSObject.Properties.Name) {
        if ($key -eq "PHPVersions") {
            $config[$key] = @($loadedConfig.$key)
        } else {
            $config[$key] = $loadedConfig.$key
        }
    }
}

# Service management functions
function Install-MariaDBService {
    try {
        $mysqld = Join-Path $config.MariaDBPath "mysqld.exe"
        if (-not (Test-Path $mysqld)) {
            return "MariaDB executable not found at $mysqld"
        }
        
        # Install MariaDB as Windows service
        $installCmd = "& '$mysqld' --install MySQL --defaults-file=""$((Split-Path $config.MariaDBPath))\my.ini"""
        Invoke-Expression $installCmd
        
        # Set service to automatic startup
        Set-Service -Name "MySQL" -StartupType Automatic
        
        return "MariaDB service installed successfully"
    } catch {
        return "Error installing MariaDB service: $($_.Exception.Message)"
    }
}

function Uninstall-MariaDBService {
    try {
        # Stop service if running
        $service = Get-Service -Name "MySQL" -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Running") {
            Stop-Service -Name "MySQL" -Force
        }
        
        # Remove service
        $mysqld = Join-Path $config.MariaDBPath "mysqld.exe"
        if (Test-Path $mysqld) {
            & $mysqld --remove MySQL
        }
        
        return "MariaDB service uninstalled successfully"
    } catch {
        return "Error uninstalling MariaDB service: $($_.Exception.Message)"
    }
}

function Install-ApacheService {
    try {
        $httpd = Join-Path $config.ApachePath "httpd.exe"
        if (-not (Test-Path $httpd)) {
            return "Apache executable not found at $httpd"
        }
        
        # Install Apache as Windows service
        & $httpd -k install -n "Apache2.4"
        
        # Set service to manual startup (we want to control it manually)
        Set-Service -Name "Apache2.4" -StartupType Manual
        
        return "Apache service installed successfully"
    } catch {
        return "Error installing Apache service: $($_.Exception.Message)"
    }
}

function Uninstall-ApacheService {
    try {
        # Stop service if running
        $service = Get-Service -Name "Apache2.4" -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Running") {
            Stop-Service -Name "Apache2.4" -Force
        }
        
        # Remove service
        $httpd = Join-Path $config.ApachePath "httpd.exe"
        if (Test-Path $httpd) {
            & $httpd -k uninstall -n "Apache2.4"
        }
        
        return "Apache service uninstalled successfully"
    } catch {
        return "Error uninstalling Apache service: $($_.Exception.Message)"
    }
}

function Register-NginxService {
    try {
        $nginx = Join-Path $config.NginxPath "nginx.exe"
        if (-not (Test-Path $nginx)) {
            return "Nginx executable not found at $nginx"
        }
        
        # Create NSSM service for Nginx (requires NSSM to be installed)
        $nssm = Get-Command "nssm.exe" -ErrorAction SilentlyContinue
        if (-not $nssm) {
            return "NSSM (Non-Sucking Service Manager) is required to run Nginx as a service. Please install NSSM first."
        }
        
        # Install Nginx service using NSSM
        & nssm install "Nginx" $nginx
        & nssm set "Nginx" AppDirectory $config.NginxPath
        & nssm set "Nginx" StartupType Manual
        
        return "Nginx service registered successfully using NSSM"
    } catch {
        return "Error registering Nginx service: $($_.Exception.Message)"
    }
}

function Unregister-NginxService {
    try {
        # Stop service if running
        $service = Get-Service -Name "Nginx" -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Running") {
            Stop-Service -Name "Nginx" -Force
        }
        
        # Remove service using NSSM
        $nssm = Get-Command "nssm.exe" -ErrorAction SilentlyContinue
        if ($nssm) {
            & nssm remove "Nginx" confirm
        }
        
        return "Nginx service unregistered successfully"
    } catch {
        return "Error unregistering Nginx service: $($_.Exception.Message)"
    }
}

function Install-PHPVersions {
    $results = @()
    
    foreach ($version in $config.PHPVersions) {
        $phpPath = Join-Path $config.PHPBasePath $version
        
        if (-not (Test-Path $phpPath)) {
            $results += "PHP $version`: Directory not found at $phpPath - Please download and extract PHP $version to this location"
        } else {
            $phpExe = Join-Path $phpPath "php.exe"
            if (Test-Path $phpExe) {
                # Create php.ini if it doesn't exist
                $phpIni = Join-Path $phpPath "php.ini"
                if (-not (Test-Path $phpIni)) {
                    $phpIniDev = Join-Path $phpPath "php.ini-development"
                    if (Test-Path $phpIniDev) {
                        Copy-Item $phpIniDev $phpIni
                        $results += "PHP $version`: php.ini created from development template"
                    }
                }
                $results += "PHP $version`: OK"
            } else {
                $results += "PHP $version`: php.exe not found in $phpPath"
            }
        }
    }
    
    return $results -join "`n"
}

# Download helper functions
function Get-DownloadUrls {
    return @{
        "MariaDB" = "https://mariadb.org/download/"
        "Apache" = "https://httpd.apache.org/download.cgi"
        "Nginx" = "http://nginx.org/en/download.html"
        "PHP" = "https://windows.php.net/download/"
        "NSSM" = "https://nssm.cc/download"
        "XAMPP" = "https://www.apachefriends.org/download.html"
    }
}

function Show-DownloadInfo {
    $urls = Get-DownloadUrls()
    $message = "Download URLs for manual installation:`n`n"
    
    foreach ($key in $urls.Keys) {
        $message += "$key`: $($urls[$key])`n"
    }
    
    $message += "`n`nRecommendation: For easier setup, consider using XAMPP which includes Apache, MariaDB, and PHP.`n"
    $message += "After installation, use the Configuration tool to set the correct paths."
    
    [System.Windows.Forms.MessageBox]::Show($message, "Download Information", "OK", "Information")
}

# Create installer GUI
$form = New-Object System.Windows.Forms.Form
$form.Text = "Local Server Installer"
$form.Size = New-Object System.Drawing.Size(600, 500)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

# Installation options
$grpInstall = New-Object System.Windows.Forms.GroupBox
$grpInstall.Location = New-Object System.Drawing.Point(20, 20)
$grpInstall.Size = New-Object System.Drawing.Size(540, 150)
$grpInstall.Text = "Service Installation (Requires Admin Rights)"

$btnInstallMariaDB = New-Object System.Windows.Forms.Button
$btnInstallMariaDB.Location = New-Object System.Drawing.Point(20, 30)
$btnInstallMariaDB.Size = New-Object System.Drawing.Size(120, 30)
$btnInstallMariaDB.Text = "Install MariaDB Service"
$btnInstallMariaDB.Add_Click({
    $result = Install-MariaDBService
    [System.Windows.Forms.MessageBox]::Show($result, "MariaDB Installation")
})

$btnUninstallMariaDB = New-Object System.Windows.Forms.Button
$btnUninstallMariaDB.Location = New-Object System.Drawing.Point(150, 30)
$btnUninstallMariaDB.Size = New-Object System.Drawing.Size(120, 30)
$btnUninstallMariaDB.Text = "Uninstall MariaDB Service"
$btnUninstallMariaDB.Add_Click({
    $result = Uninstall-MariaDBService
    [System.Windows.Forms.MessageBox]::Show($result, "MariaDB Uninstallation")
})

$btnInstallApache = New-Object System.Windows.Forms.Button
$btnInstallApache.Location = New-Object System.Drawing.Point(20, 70)
$btnInstallApache.Size = New-Object System.Drawing.Size(120, 30)
$btnInstallApache.Text = "Install Apache Service"
$btnInstallApache.Add_Click({
    $result = Install-ApacheService
    [System.Windows.Forms.MessageBox]::Show($result, "Apache Installation")
})

$btnUninstallApache = New-Object System.Windows.Forms.Button
$btnUninstallApache.Location = New-Object System.Drawing.Point(150, 70)
$btnUninstallApache.Size = New-Object System.Drawing.Size(120, 30)
$btnUninstallApache.Text = "Uninstall Apache Service"
$btnUninstallApache.Add_Click({
    $result = Uninstall-ApacheService
    [System.Windows.Forms.MessageBox]::Show($result, "Apache Uninstallation")
})

$btnRegisterNginx = New-Object System.Windows.Forms.Button
$btnRegisterNginx.Location = New-Object System.Drawing.Point(20, 110)
$btnRegisterNginx.Size = New-Object System.Drawing.Size(120, 30)
$btnRegisterNginx.Text = "Register Nginx Service"
$btnRegisterNginx.Add_Click({
    $result = Register-NginxService
    [System.Windows.Forms.MessageBox]::Show($result, "Nginx Registration")
})

$btnUnregisterNginx = New-Object System.Windows.Forms.Button
$btnUnregisterNginx.Location = New-Object System.Drawing.Point(150, 110)
$btnUnregisterNginx.Size = New-Object System.Drawing.Size(120, 30)
$btnUnregisterNginx.Text = "Unregister Nginx Service"
$btnUnregisterNginx.Add_Click({
    $result = Unregister-NginxService
    [System.Windows.Forms.MessageBox]::Show($result, "Nginx Unregistration")
})

$grpInstall.Controls.AddRange(@(
    $btnInstallMariaDB, $btnUninstallMariaDB,
    $btnInstallApache, $btnUninstallApache,
    $btnRegisterNginx, $btnUnregisterNginx
))

# PHP Management
$grpPHP = New-Object System.Windows.Forms.GroupBox
$grpPHP.Location = New-Object System.Drawing.Point(20, 180)
$grpPHP.Size = New-Object System.Drawing.Size(540, 80)
$grpPHP.Text = "PHP Management"

$btnCheckPHP = New-Object System.Windows.Forms.Button
$btnCheckPHP.Location = New-Object System.Drawing.Point(20, 30)
$btnCheckPHP.Size = New-Object System.Drawing.Size(120, 30)
$btnCheckPHP.Text = "Check PHP Versions"
$btnCheckPHP.Add_Click({
    $result = Install-PHPVersions
    [System.Windows.Forms.MessageBox]::Show($result, "PHP Version Check")
})

$grpPHP.Controls.Add($btnCheckPHP)

# Download Information
$grpDownload = New-Object System.Windows.Forms.GroupBox
$grpDownload.Location = New-Object System.Drawing.Point(20, 270)
$grpDownload.Size = New-Object System.Drawing.Size(540, 100)
$grpDownload.Text = "Download Information"

$btnDownloadInfo = New-Object System.Windows.Forms.Button
$btnDownloadInfo.Location = New-Object System.Drawing.Point(20, 30)
$btnDownloadInfo.Size = New-Object System.Drawing.Size(150, 30)
$btnDownloadInfo.Text = "Show Download URLs"
$btnDownloadInfo.Add_Click({
    Show-DownloadInfo
})

$lblDownloadNote = New-Object System.Windows.Forms.Label
$lblDownloadNote.Location = New-Object System.Drawing.Point(20, 70)
$lblDownloadNote.Size = New-Object System.Drawing.Size(500, 20)
$lblDownloadNote.Text = "Note: Components must be downloaded and installed manually before using this installer."

$grpDownload.Controls.AddRange(@($btnDownloadInfo, $lblDownloadNote))

# Service Status
$grpStatus = New-Object System.Windows.Forms.GroupBox
$grpStatus.Location = New-Object System.Drawing.Point(20, 380)
$grpStatus.Size = New-Object System.Drawing.Size(540, 80)
$grpStatus.Text = "Current Service Status"

$lblStatusInfo = New-Object System.Windows.Forms.Label
$lblStatusInfo.Location = New-Object System.Drawing.Point(20, 30)
$lblStatusInfo.Size = New-Object System.Drawing.Size(500, 40)
$lblStatusInfo.Text = "Click Refresh to check current service status"

$btnRefreshStatus = New-Object System.Windows.Forms.Button
$btnRefreshStatus.Location = New-Object System.Drawing.Point(450, 30)
$btnRefreshStatus.Size = New-Object System.Drawing.Size(70, 30)
$btnRefreshStatus.Text = "Refresh"
$btnRefreshStatus.Add_Click({
    $status = @()
    
    # Check MariaDB
    $mariaService = Get-Service -Name "MySQL" -ErrorAction SilentlyContinue
    $status += "MariaDB: $(if ($mariaService) { $mariaService.Status } else { 'Not Installed' })"
    
    # Check Apache
    $apacheService = Get-Service -Name "Apache2.4" -ErrorAction SilentlyContinue
    $status += "Apache: $(if ($apacheService) { $apacheService.Status } else { 'Not Installed' })"
    
    # Check Nginx
    $nginxService = Get-Service -Name "Nginx" -ErrorAction SilentlyContinue
    $status += "Nginx: $(if ($nginxService) { $nginxService.Status } else { 'Not Registered' })"
    
    $lblStatusInfo.Text = $status -join " | "
})

$grpStatus.Controls.AddRange(@($lblStatusInfo, $btnRefreshStatus))

# Add controls to form
$form.Controls.AddRange(@($grpInstall, $grpPHP, $grpDownload, $grpStatus))

# Initial status check
$btnRefreshStatus.PerformClick()

# Show the form
[void]$form.ShowDialog()