# Local Server Control Panel
# PowerShell GUI for managing MariaDB, Apache, Nginx, and PHP versions

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Configuration
$script:Config = @{
    MariaDBPath = ".\bin\mariadb"
    ApachePath = ".\bin\apache"
    NginxPath = ".\bin\nginx"
    PHPBasePath = ".\bin\php"
    PHPVersions = @("7.4", "8.0", "8.1", "8.2", "8.3")
    CurrentPHPVersion = "8.2"
    CurrentWebServer = "none" # none, apache, nginx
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

# Load configuration from file if exists
$configFile = Join-Path $PSScriptRoot "config.json"
if (Test-Path $configFile) {
    $loadedConfig = Get-Content $configFile | ConvertFrom-Json
    foreach ($key in $loadedConfig.PSObject.Properties.Name) {
        $script:Config[$key] = $loadedConfig.$key
    }
}

# Save configuration to file
function Save-Config {
    $script:Config | ConvertTo-Json | Set-Content $configFile
}

# Service management functions
function Get-ServiceStatus {
    param($ServiceName)
    try {
        $service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
        if ($service) {
            return $service.Status.ToString()
        }
    } catch {}
    return "Not Found"
}

function Start-MariaDB {
    try {
        $service = Get-Service -Name "MySQL" -ErrorAction SilentlyContinue
        if ($service) {
            Start-Service -Name "MySQL"
            return "MariaDB service started successfully"
        } else {
            # Try starting via executable
            $mysqld = Join-Path (Resolve-LocalPath $script:Config.MariaDBPath) "mysqld.exe"
            if (Test-Path $mysqld) {
                Start-Process -FilePath $mysqld -WindowStyle Hidden
                return "MariaDB started via executable"
            }
        }
    } catch {
        return "Error starting MariaDB: $($_.Exception.Message)"
    }
    return "MariaDB not found"
}

function Stop-MariaDB {
    try {
        $service = Get-Service -Name "MySQL" -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq "Running") {
            Stop-Service -Name "MySQL" -Force
            return "MariaDB service stopped successfully"
        } else {
            # Try stopping via mysqladmin
            $mysqladmin = Join-Path (Resolve-LocalPath $script:Config.MariaDBPath) "mysqladmin.exe"
            if (Test-Path $mysqladmin) {
                & $mysqladmin -u root shutdown
                return "MariaDB stopped via mysqladmin"
            }
        }
    } catch {
        return "Error stopping MariaDB: $($_.Exception.Message)"
    }
    return "MariaDB not running or not found"
}

function Start-ApacheServer {
    param($PHPVersion)
    
    if ($script:Config.CurrentWebServer -eq "nginx") {
        return "Cannot start Apache: Nginx is currently running. Stop Nginx first."
    }
    
    try {
        # Update PHP version in Apache config if needed
        Update-PHPVersion -Version $PHPVersion -WebServer "apache"
        
        $httpd = Join-Path (Resolve-LocalPath $script:Config.ApachePath) "httpd.exe"
        if (Test-Path $httpd) {
            # Check if Apache is already running
            $apacheProcess = Get-Process -Name "httpd" -ErrorAction SilentlyContinue
            if ($apacheProcess) {
                return "Apache is already running"
            }
            
            Start-Process -FilePath $httpd -WindowStyle Hidden
            $script:Config.CurrentWebServer = "apache"
            $script:Config.CurrentPHPVersion = $PHPVersion
            Save-Config
            return "Apache started successfully with PHP $PHPVersion"
        }
    } catch {
        return "Error starting Apache: $($_.Exception.Message)"
    }
    return "Apache not found"
}

function Stop-ApacheServer {
    try {
        $httpd = Join-Path (Resolve-LocalPath $script:Config.ApachePath) "httpd.exe"
        if (Test-Path $httpd) {
            & $httpd -k stop
            $script:Config.CurrentWebServer = "none"
            Save-Config
            return "Apache stopped successfully"
        }
    } catch {
        return "Error stopping Apache: $($_.Exception.Message)"
    }
    return "Apache not found"
}

function Start-NginxServer {
    param($PHPVersion)
    
    if ($script:Config.CurrentWebServer -eq "apache") {
        return "Cannot start Nginx: Apache is currently running. Stop Apache first."
    }
    
    try {
        # Update PHP version for Nginx
        Update-PHPVersion -Version $PHPVersion -WebServer "nginx"
        
        $nginx = Join-Path (Resolve-LocalPath $script:Config.NginxPath) "nginx.exe"
        if (Test-Path $nginx) {
            # Check if Nginx is already running
            $nginxProcess = Get-Process -Name "nginx" -ErrorAction SilentlyContinue
            if ($nginxProcess) {
                return "Nginx is already running"
            }
            
            Set-Location (Resolve-LocalPath $script:Config.NginxPath)
            Start-Process -FilePath $nginx -WindowStyle Hidden
            $script:Config.CurrentWebServer = "nginx"
            $script:Config.CurrentPHPVersion = $PHPVersion
            Save-Config
            return "Nginx started successfully with PHP $PHPVersion"
        }
    } catch {
        return "Error starting Nginx: $($_.Exception.Message)"
    }
    return "Nginx not found"
}

function Stop-NginxServer {
    try {
        $nginx = Join-Path (Resolve-LocalPath $script:Config.NginxPath) "nginx.exe"
        if (Test-Path $nginx) {
            Set-Location (Resolve-LocalPath $script:Config.NginxPath)
            & $nginx -s quit
            $script:Config.CurrentWebServer = "none"
            Save-Config
            return "Nginx stopped successfully"
        }
    } catch {
        return "Error stopping Nginx: $($_.Exception.Message)"
    }
    return "Nginx not found"
}

function Update-PHPVersion {
    param($Version, $WebServer)
    
    $phpPath = Join-Path (Resolve-LocalPath $script:Config.PHPBasePath) $Version
    if (-not (Test-Path $phpPath)) {
        return "PHP $Version not found at $phpPath"
    }
    
    # Update system PATH to use selected PHP version
    $phpPathResolved = Resolve-LocalPath (Join-Path $script:Config.PHPBasePath $Version)
    $env:PATH = "$phpPathResolved;" + ($env:PATH -replace [regex]::Escape("$($script:Config.PHPBasePath)\d+\.\d+;"), "")
    
    # For Apache, you might need to update httpd.conf
    if ($WebServer -eq "apache") {
        # This would require modifying Apache configuration
        # Implementation depends on your Apache setup
    }
    
    # For Nginx, update PHP-FPM configuration
    if ($WebServer -eq "nginx") {
        # Start PHP-FPM for the selected version
        $phpFpm = Join-Path $phpPath "php-cgi.exe"
        if (Test-Path $phpFpm) {
            # Kill existing PHP processes
            Get-Process -Name "php-cgi" -ErrorAction SilentlyContinue | Stop-Process -Force
            
            # Start PHP-FPM on port 9000 + version number
            $port = 9000 + [int]($Version.Replace(".", ""))
            Start-Process -FilePath $phpFpm -ArgumentList "-b 127.0.0.1:$port" -WindowStyle Hidden
        }
    }
    
    return "PHP version updated to $Version"
}

function Get-ProcessStatus {
    param($ProcessName)
    $process = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
    if ($process) {
        return "Running ($(@($process).Count) processes)"
    }
    return "Stopped"
}

# Create the main form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Local Server Control Panel"
$form.Size = New-Object System.Drawing.Size(600, 500)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

# Status labels
$lblMariaDBStatus = New-Object System.Windows.Forms.Label
$lblMariaDBStatus.Location = New-Object System.Drawing.Point(20, 20)
$lblMariaDBStatus.Size = New-Object System.Drawing.Size(200, 20)
$lblMariaDBStatus.Text = "MariaDB Status: Unknown"

$lblApacheStatus = New-Object System.Windows.Forms.Label
$lblApacheStatus.Location = New-Object System.Drawing.Point(20, 50)
$lblApacheStatus.Size = New-Object System.Drawing.Size(200, 20)
$lblApacheStatus.Text = "Apache Status: Unknown"

$lblNginxStatus = New-Object System.Windows.Forms.Label
$lblNginxStatus.Location = New-Object System.Drawing.Point(20, 80)
$lblNginxStatus.Size = New-Object System.Drawing.Size(200, 20)
$lblNginxStatus.Text = "Nginx Status: Unknown"

$lblCurrentServer = New-Object System.Windows.Forms.Label
$lblCurrentServer.Location = New-Object System.Drawing.Point(20, 110)
$lblCurrentServer.Size = New-Object System.Drawing.Size(300, 20)
$lblCurrentServer.Text = "Current Web Server: None"
$lblCurrentServer.Font = New-Object System.Drawing.Font("Microsoft Sans Serif", 9, [System.Drawing.FontStyle]::Bold)

$lblCurrentPHP = New-Object System.Windows.Forms.Label
$lblCurrentPHP.Location = New-Object System.Drawing.Point(20, 140)
$lblCurrentPHP.Size = New-Object System.Drawing.Size(300, 20)
$lblCurrentPHP.Text = "Current PHP Version: None"
$lblCurrentPHP.Font = New-Object System.Drawing.Font("Microsoft Sans Serif", 9, [System.Drawing.FontStyle]::Bold)

# MariaDB controls
$grpMariaDB = New-Object System.Windows.Forms.GroupBox
$grpMariaDB.Location = New-Object System.Drawing.Point(20, 170)
$grpMariaDB.Size = New-Object System.Drawing.Size(540, 80)
$grpMariaDB.Text = "MariaDB Control"

$btnMariaDBStart = New-Object System.Windows.Forms.Button
$btnMariaDBStart.Location = New-Object System.Drawing.Point(20, 30)
$btnMariaDBStart.Size = New-Object System.Drawing.Size(80, 30)
$btnMariaDBStart.Text = "Start"
$btnMariaDBStart.Add_Click({
    $result = Start-MariaDB
    [System.Windows.Forms.MessageBox]::Show($result, "MariaDB Start")
    Update-Status
})

$btnMariaDBStop = New-Object System.Windows.Forms.Button
$btnMariaDBStop.Location = New-Object System.Drawing.Point(110, 30)
$btnMariaDBStop.Size = New-Object System.Drawing.Size(80, 30)
$btnMariaDBStop.Text = "Stop"
$btnMariaDBStop.Add_Click({
    $result = Stop-MariaDB
    [System.Windows.Forms.MessageBox]::Show($result, "MariaDB Stop")
    Update-Status
})

$btnMariaDBRestart = New-Object System.Windows.Forms.Button
$btnMariaDBRestart.Location = New-Object System.Drawing.Point(200, 30)
$btnMariaDBRestart.Size = New-Object System.Drawing.Size(80, 30)
$btnMariaDBRestart.Text = "Restart"
$btnMariaDBRestart.Add_Click({
    $result1 = Stop-MariaDB
    Start-Sleep -Seconds 2
    $result2 = Start-MariaDB
    [System.Windows.Forms.MessageBox]::Show("Stop: $result1`nStart: $result2", "MariaDB Restart")
    Update-Status
})

$grpMariaDB.Controls.AddRange(@($btnMariaDBStart, $btnMariaDBStop, $btnMariaDBRestart))

# Apache controls
$grpApache = New-Object System.Windows.Forms.GroupBox
$grpApache.Location = New-Object System.Drawing.Point(20, 260)
$grpApache.Size = New-Object System.Drawing.Size(540, 80)
$grpApache.Text = "Apache Control"

$btnApacheStart = New-Object System.Windows.Forms.Button
$btnApacheStart.Location = New-Object System.Drawing.Point(20, 30)
$btnApacheStart.Size = New-Object System.Drawing.Size(80, 30)
$btnApacheStart.Text = "Start"
$btnApacheStart.Add_Click({
    $selectedPHP = $cmbPHPVersion.SelectedItem
    if (-not $selectedPHP) { $selectedPHP = $script:Config.CurrentPHPVersion }
    $result = Start-ApacheServer -PHPVersion $selectedPHP
    [System.Windows.Forms.MessageBox]::Show($result, "Apache Start")
    Update-Status
})

$btnApacheStop = New-Object System.Windows.Forms.Button
$btnApacheStop.Location = New-Object System.Drawing.Point(110, 30)
$btnApacheStop.Size = New-Object System.Drawing.Size(80, 30)
$btnApacheStop.Text = "Stop"
$btnApacheStop.Add_Click({
    $result = Stop-ApacheServer
    [System.Windows.Forms.MessageBox]::Show($result, "Apache Stop")
    Update-Status
})

$btnApacheRestart = New-Object System.Windows.Forms.Button
$btnApacheRestart.Location = New-Object System.Drawing.Point(200, 30)
$btnApacheRestart.Size = New-Object System.Drawing.Size(80, 30)
$btnApacheRestart.Text = "Restart"
$btnApacheRestart.Add_Click({
    $selectedPHP = $cmbPHPVersion.SelectedItem
    if (-not $selectedPHP) { $selectedPHP = $script:Config.CurrentPHPVersion }
    $result1 = Stop-ApacheServer
    Start-Sleep -Seconds 2
    $result2 = Start-ApacheServer -PHPVersion $selectedPHP
    [System.Windows.Forms.MessageBox]::Show("Stop: $result1`nStart: $result2", "Apache Restart")
    Update-Status
})

# PHP Version selector for Apache
$lblPHPApache = New-Object System.Windows.Forms.Label
$lblPHPApache.Location = New-Object System.Drawing.Point(300, 20)
$lblPHPApache.Size = New-Object System.Drawing.Size(80, 20)
$lblPHPApache.Text = "PHP Version:"

$cmbPHPVersion = New-Object System.Windows.Forms.ComboBox
$cmbPHPVersion.Location = New-Object System.Drawing.Point(300, 40)
$cmbPHPVersion.Size = New-Object System.Drawing.Size(100, 20)
$cmbPHPVersion.DropDownStyle = "DropDownList"
$script:Config.PHPVersions | ForEach-Object { $cmbPHPVersion.Items.Add($_) }
$cmbPHPVersion.SelectedItem = $script:Config.CurrentPHPVersion

$grpApache.Controls.AddRange(@($btnApacheStart, $btnApacheStop, $btnApacheRestart, $lblPHPApache, $cmbPHPVersion))

# Nginx controls
$grpNginx = New-Object System.Windows.Forms.GroupBox
$grpNginx.Location = New-Object System.Drawing.Point(20, 350)
$grpNginx.Size = New-Object System.Drawing.Size(540, 80)
$grpNginx.Text = "Nginx Control"

$btnNginxStart = New-Object System.Windows.Forms.Button
$btnNginxStart.Location = New-Object System.Drawing.Point(20, 30)
$btnNginxStart.Size = New-Object System.Drawing.Size(80, 30)
$btnNginxStart.Text = "Start"
$btnNginxStart.Add_Click({
    $selectedPHP = $cmbPHPVersionNginx.SelectedItem
    if (-not $selectedPHP) { $selectedPHP = $script:Config.CurrentPHPVersion }
    $result = Start-NginxServer -PHPVersion $selectedPHP
    [System.Windows.Forms.MessageBox]::Show($result, "Nginx Start")
    Update-Status
})

$btnNginxStop = New-Object System.Windows.Forms.Button
$btnNginxStop.Location = New-Object System.Drawing.Point(110, 30)
$btnNginxStop.Size = New-Object System.Drawing.Size(80, 30)
$btnNginxStop.Text = "Stop"
$btnNginxStop.Add_Click({
    $result = Stop-NginxServer
    [System.Windows.Forms.MessageBox]::Show($result, "Nginx Stop")
    Update-Status
})

$btnNginxRestart = New-Object System.Windows.Forms.Button
$btnNginxRestart.Location = New-Object System.Drawing.Point(200, 30)
$btnNginxRestart.Size = New-Object System.Drawing.Size(80, 30)
$btnNginxRestart.Text = "Restart"
$btnNginxRestart.Add_Click({
    $selectedPHP = $cmbPHPVersionNginx.SelectedItem
    if (-not $selectedPHP) { $selectedPHP = $script:Config.CurrentPHPVersion }
    $result1 = Stop-NginxServer
    Start-Sleep -Seconds 2
    $result2 = Start-NginxServer -PHPVersion $selectedPHP
    [System.Windows.Forms.MessageBox]::Show("Stop: $result1`nStart: $result2", "Nginx Restart")
    Update-Status
})

# PHP Version selector for Nginx
$lblPHPNginx = New-Object System.Windows.Forms.Label
$lblPHPNginx.Location = New-Object System.Drawing.Point(300, 20)
$lblPHPNginx.Size = New-Object System.Drawing.Size(80, 20)
$lblPHPNginx.Text = "PHP Version:"

$cmbPHPVersionNginx = New-Object System.Windows.Forms.ComboBox
$cmbPHPVersionNginx.Location = New-Object System.Drawing.Point(300, 40)
$cmbPHPVersionNginx.Size = New-Object System.Drawing.Size(100, 20)
$cmbPHPVersionNginx.DropDownStyle = "DropDownList"
$script:Config.PHPVersions | ForEach-Object { $cmbPHPVersionNginx.Items.Add($_) }
$cmbPHPVersionNginx.SelectedItem = $script:Config.CurrentPHPVersion

$grpNginx.Controls.AddRange(@($btnNginxStart, $btnNginxStop, $btnNginxRestart, $lblPHPNginx, $cmbPHPVersionNginx))

# Configuration button
$btnConfig = New-Object System.Windows.Forms.Button
$btnConfig.Location = New-Object System.Drawing.Point(450, 20)
$btnConfig.Size = New-Object System.Drawing.Size(100, 30)
$btnConfig.Text = "Configuration"
$btnConfig.Add_Click({
    & "$PSScriptRoot\ConfigEditor.ps1"
})

# Refresh button
$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Location = New-Object System.Drawing.Point(450, 60)
$btnRefresh.Size = New-Object System.Drawing.Size(100, 30)
$btnRefresh.Text = "Refresh Status"
$btnRefresh.Add_Click({
    Update-Status
})

# Update status function
function Update-Status {
    $lblMariaDBStatus.Text = "MariaDB Status: $(Get-ServiceStatus 'MySQL')"
    $lblApacheStatus.Text = "Apache Status: $(Get-ProcessStatus 'httpd')"
    $lblNginxStatus.Text = "Nginx Status: $(Get-ProcessStatus 'nginx')"
    $lblCurrentServer.Text = "Current Web Server: $($script:Config.CurrentWebServer)"
    $lblCurrentPHP.Text = "Current PHP Version: $($script:Config.CurrentPHPVersion)"
}

# Add all controls to form
$form.Controls.AddRange(@(
    $lblMariaDBStatus, $lblApacheStatus, $lblNginxStatus, $lblCurrentServer, $lblCurrentPHP,
    $grpMariaDB, $grpApache, $grpNginx, $btnConfig, $btnRefresh
))

# Initial status update
Update-Status

# Show the form
[void]$form.ShowDialog()