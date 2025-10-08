# Configuration Editor for Local Server Control Panel

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Load current configuration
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

# Create configuration form
$configForm = New-Object System.Windows.Forms.Form
$configForm.Text = "Server Configuration"
$configForm.Size = New-Object System.Drawing.Size(500, 600)
$configForm.StartPosition = "CenterScreen"
$configForm.FormBorderStyle = "FixedSingle"
$configForm.MaximizeBox = $false

# MariaDB Path
$lblMariaDB = New-Object System.Windows.Forms.Label
$lblMariaDB.Location = New-Object System.Drawing.Point(20, 20)
$lblMariaDB.Size = New-Object System.Drawing.Size(100, 20)
$lblMariaDB.Text = "MariaDB Path:"

$txtMariaDB = New-Object System.Windows.Forms.TextBox
$txtMariaDB.Location = New-Object System.Drawing.Point(130, 20)
$txtMariaDB.Size = New-Object System.Drawing.Size(250, 20)
$txtMariaDB.Text = $config.MariaDBPath

$btnBrowseMariaDB = New-Object System.Windows.Forms.Button
$btnBrowseMariaDB.Location = New-Object System.Drawing.Point(390, 19)
$btnBrowseMariaDB.Size = New-Object System.Drawing.Size(75, 23)
$btnBrowseMariaDB.Text = "Browse"
$btnBrowseMariaDB.Add_Click({
    $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderDialog.SelectedPath = $txtMariaDB.Text
    if ($folderDialog.ShowDialog() -eq "OK") {
        $txtMariaDB.Text = $folderDialog.SelectedPath
    }
})

# Apache Path
$lblApache = New-Object System.Windows.Forms.Label
$lblApache.Location = New-Object System.Drawing.Point(20, 60)
$lblApache.Size = New-Object System.Drawing.Size(100, 20)
$lblApache.Text = "Apache Path:"

$txtApache = New-Object System.Windows.Forms.TextBox
$txtApache.Location = New-Object System.Drawing.Point(130, 60)
$txtApache.Size = New-Object System.Drawing.Size(250, 20)
$txtApache.Text = $config.ApachePath

$btnBrowseApache = New-Object System.Windows.Forms.Button
$btnBrowseApache.Location = New-Object System.Drawing.Point(390, 59)
$btnBrowseApache.Size = New-Object System.Drawing.Size(75, 23)
$btnBrowseApache.Text = "Browse"
$btnBrowseApache.Add_Click({
    $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderDialog.SelectedPath = $txtApache.Text
    if ($folderDialog.ShowDialog() -eq "OK") {
        $txtApache.Text = $folderDialog.SelectedPath
    }
})

# Nginx Path
$lblNginx = New-Object System.Windows.Forms.Label
$lblNginx.Location = New-Object System.Drawing.Point(20, 100)
$lblNginx.Size = New-Object System.Drawing.Size(100, 20)
$lblNginx.Text = "Nginx Path:"

$txtNginx = New-Object System.Windows.Forms.TextBox
$txtNginx.Location = New-Object System.Drawing.Point(130, 100)
$txtNginx.Size = New-Object System.Drawing.Size(250, 20)
$txtNginx.Text = $config.NginxPath

$btnBrowseNginx = New-Object System.Windows.Forms.Button
$btnBrowseNginx.Location = New-Object System.Drawing.Point(390, 99)
$btnBrowseNginx.Size = New-Object System.Drawing.Size(75, 23)
$btnBrowseNginx.Text = "Browse"
$btnBrowseNginx.Add_Click({
    $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderDialog.SelectedPath = $txtNginx.Text
    if ($folderDialog.ShowDialog() -eq "OK") {
        $txtNginx.Text = $folderDialog.SelectedPath
    }
})

# PHP Base Path
$lblPHPBase = New-Object System.Windows.Forms.Label
$lblPHPBase.Location = New-Object System.Drawing.Point(20, 140)
$lblPHPBase.Size = New-Object System.Drawing.Size(100, 20)
$lblPHPBase.Text = "PHP Base Path:"

$txtPHPBase = New-Object System.Windows.Forms.TextBox
$txtPHPBase.Location = New-Object System.Drawing.Point(130, 140)
$txtPHPBase.Size = New-Object System.Drawing.Size(250, 20)
$txtPHPBase.Text = $config.PHPBasePath

$btnBrowsePHPBase = New-Object System.Windows.Forms.Button
$btnBrowsePHPBase.Location = New-Object System.Drawing.Point(390, 139)
$btnBrowsePHPBase.Size = New-Object System.Drawing.Size(75, 23)
$btnBrowsePHPBase.Text = "Browse"
$btnBrowsePHPBase.Add_Click({
    $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderDialog.SelectedPath = $txtPHPBase.Text
    if ($folderDialog.ShowDialog() -eq "OK") {
        $txtPHPBase.Text = $folderDialog.SelectedPath
    }
})

# PHP Versions
$lblPHPVersions = New-Object System.Windows.Forms.Label
$lblPHPVersions.Location = New-Object System.Drawing.Point(20, 180)
$lblPHPVersions.Size = New-Object System.Drawing.Size(100, 20)
$lblPHPVersions.Text = "PHP Versions:"

$lstPHPVersions = New-Object System.Windows.Forms.ListBox
$lstPHPVersions.Location = New-Object System.Drawing.Point(130, 180)
$lstPHPVersions.Size = New-Object System.Drawing.Size(120, 120)
foreach ($version in $config.PHPVersions) {
    $lstPHPVersions.Items.Add($version)
}

$txtNewPHPVersion = New-Object System.Windows.Forms.TextBox
$txtNewPHPVersion.Location = New-Object System.Drawing.Point(260, 180)
$txtNewPHPVersion.Size = New-Object System.Drawing.Size(60, 20)
$txtNewPHPVersion.PlaceholderText = "e.g. 8.4"

$btnAddPHP = New-Object System.Windows.Forms.Button
$btnAddPHP.Location = New-Object System.Drawing.Point(330, 179)
$btnAddPHP.Size = New-Object System.Drawing.Size(50, 23)
$btnAddPHP.Text = "Add"
$btnAddPHP.Add_Click({
    if ($txtNewPHPVersion.Text -and $txtNewPHPVersion.Text -notin $lstPHPVersions.Items) {
        $lstPHPVersions.Items.Add($txtNewPHPVersion.Text)
        $txtNewPHPVersion.Text = ""
    }
})

$btnRemovePHP = New-Object System.Windows.Forms.Button
$btnRemovePHP.Location = New-Object System.Drawing.Point(390, 179)
$btnRemovePHP.Size = New-Object System.Drawing.Size(75, 23)
$btnRemovePHP.Text = "Remove"
$btnRemovePHP.Add_Click({
    if ($lstPHPVersions.SelectedIndex -ge 0) {
        $lstPHPVersions.Items.RemoveAt($lstPHPVersions.SelectedIndex)
    }
})

# Current PHP Version
$lblCurrentPHP = New-Object System.Windows.Forms.Label
$lblCurrentPHP.Location = New-Object System.Drawing.Point(20, 320)
$lblCurrentPHP.Size = New-Object System.Drawing.Size(120, 20)
$lblCurrentPHP.Text = "Current PHP Version:"

$cmbCurrentPHP = New-Object System.Windows.Forms.ComboBox
$cmbCurrentPHP.Location = New-Object System.Drawing.Point(150, 320)
$cmbCurrentPHP.Size = New-Object System.Drawing.Size(100, 20)
$cmbCurrentPHP.DropDownStyle = "DropDownList"
foreach ($version in $config.PHPVersions) {
    $cmbCurrentPHP.Items.Add($version)
}
$cmbCurrentPHP.SelectedItem = $config.CurrentPHPVersion

# Auto-detect button
$btnAutoDetect = New-Object System.Windows.Forms.Button
$btnAutoDetect.Location = New-Object System.Drawing.Point(20, 360)
$btnAutoDetect.Size = New-Object System.Drawing.Size(120, 30)
$btnAutoDetect.Text = "Auto-Detect Paths"
$btnAutoDetect.Add_Click({
    # Auto-detect common installation paths
    $detectedPaths = @{}
    
    # Check for XAMPP
    if (Test-Path "C:\xampp") {
        $detectedPaths["Apache"] = "C:\xampp\apache\bin"
        $detectedPaths["MariaDB"] = "C:\xampp\mysql\bin"
    }
    
    # Check for standalone installations
    if (Test-Path "C:\nginx") {
        $detectedPaths["Nginx"] = "C:\nginx"
    }
    
    if (Test-Path "C:\php") {
        $detectedPaths["PHP"] = "C:\php"
    }
    
    # Check Program Files
    $programFiles = @("C:\Program Files", "C:\Program Files (x86)")
    foreach ($pf in $programFiles) {
        if (Test-Path "$pf\nginx") {
            $detectedPaths["Nginx"] = "$pf\nginx"
        }
        if (Test-Path "$pf\Apache24") {
            $detectedPaths["Apache"] = "$pf\Apache24\bin"
        }
        if (Test-Path "$pf\MariaDB*") {
            $mariaPath = Get-ChildItem "$pf\MariaDB*" | Select-Object -First 1
            $detectedPaths["MariaDB"] = "$($mariaPath.FullName)\bin"
        }
    }
    
    $message = "Auto-detected paths:`n"
    foreach ($key in $detectedPaths.Keys) {
        $message += "$key`: $($detectedPaths[$key])`n"
    }
    
    if ($detectedPaths.Count -eq 0) {
        $message = "No standard installations detected."
    } else {
        $result = [System.Windows.Forms.MessageBox]::Show($message + "`nApply these paths?", "Auto-Detection", "YesNo")
        if ($result -eq "Yes") {
            if ($detectedPaths.ContainsKey("Apache")) { $txtApache.Text = $detectedPaths["Apache"] }
            if ($detectedPaths.ContainsKey("MariaDB")) { $txtMariaDB.Text = $detectedPaths["MariaDB"] }
            if ($detectedPaths.ContainsKey("Nginx")) { $txtNginx.Text = $detectedPaths["Nginx"] }
            if ($detectedPaths.ContainsKey("PHP")) { $txtPHPBase.Text = $detectedPaths["PHP"] }
        }
    }
    
    if ($detectedPaths.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show($message, "Auto-Detection")
    }
})

# Test Paths button
$btnTestPaths = New-Object System.Windows.Forms.Button
$btnTestPaths.Location = New-Object System.Drawing.Point(150, 360)
$btnTestPaths.Size = New-Object System.Drawing.Size(100, 30)
$btnTestPaths.Text = "Test Paths"
$btnTestPaths.Add_Click({
    $results = @()
    
    # Test MariaDB
    $mysqld = Join-Path $txtMariaDB.Text "mysqld.exe"
    $results += "MariaDB: $(if (Test-Path $mysqld) { 'OK' } else { 'Not Found' })"
    
    # Test Apache
    $httpd = Join-Path $txtApache.Text "httpd.exe"
    $results += "Apache: $(if (Test-Path $httpd) { 'OK' } else { 'Not Found' })"
    
    # Test Nginx
    $nginx = Join-Path $txtNginx.Text "nginx.exe"
    $results += "Nginx: $(if (Test-Path $nginx) { 'OK' } else { 'Not Found' })"
    
    # Test PHP versions
    $phpResults = @()
    foreach ($version in $lstPHPVersions.Items) {
        $phpPath = Join-Path $txtPHPBase.Text $version
        $phpExe = Join-Path $phpPath "php.exe"
        $phpResults += "$version`: $(if (Test-Path $phpExe) { 'OK' } else { 'Not Found' })"
    }
    
    $message = ($results -join "`n") + "`n`nPHP Versions:`n" + ($phpResults -join "`n")
    [System.Windows.Forms.MessageBox]::Show($message, "Path Test Results")
})

# Save and Cancel buttons
$btnSave = New-Object System.Windows.Forms.Button
$btnSave.Location = New-Object System.Drawing.Point(300, 520)
$btnSave.Size = New-Object System.Drawing.Size(75, 30)
$btnSave.Text = "Save"
$btnSave.Add_Click({
    # Update configuration
    $newConfig = @{
        MariaDBPath = $txtMariaDB.Text
        ApachePath = $txtApache.Text
        NginxPath = $txtNginx.Text
        PHPBasePath = $txtPHPBase.Text
        PHPVersions = @($lstPHPVersions.Items)
        CurrentPHPVersion = $cmbCurrentPHP.SelectedItem
        CurrentWebServer = $config.CurrentWebServer
    }
    
    # Save to file
    $newConfig | ConvertTo-Json | Set-Content $configFile
    [System.Windows.Forms.MessageBox]::Show("Configuration saved successfully!", "Save Configuration")
    $configForm.Close()
})

$btnCancel = New-Object System.Windows.Forms.Button
$btnCancel.Location = New-Object System.Drawing.Point(390, 520)
$btnCancel.Size = New-Object System.Drawing.Size(75, 30)
$btnCancel.Text = "Cancel"
$btnCancel.Add_Click({
    $configForm.Close()
})

# Add controls to form
$configForm.Controls.AddRange(@(
    $lblMariaDB, $txtMariaDB, $btnBrowseMariaDB,
    $lblApache, $txtApache, $btnBrowseApache,
    $lblNginx, $txtNginx, $btnBrowseNginx,
    $lblPHPBase, $txtPHPBase, $btnBrowsePHPBase,
    $lblPHPVersions, $lstPHPVersions, $txtNewPHPVersion, $btnAddPHP, $btnRemovePHP,
    $lblCurrentPHP, $cmbCurrentPHP,
    $btnAutoDetect, $btnTestPaths,
    $btnSave, $btnCancel
))

# Show the form
[void]$configForm.ShowDialog()