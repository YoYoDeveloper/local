# Local Server Control Panel Launcher
# Main entry point for the Local Server Management System

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Create launcher form
$launcherForm = New-Object System.Windows.Forms.Form
$launcherForm.Text = "Local Server Management"
$launcherForm.Size = New-Object System.Drawing.Size(400, 300)
$launcherForm.StartPosition = "CenterScreen"
$launcherForm.FormBorderStyle = "FixedSingle"
$launcherForm.MaximizeBox = $false

# Title
$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Location = New-Object System.Drawing.Point(50, 20)
$lblTitle.Size = New-Object System.Drawing.Size(300, 30)
$lblTitle.Text = "Local Server Control Panel"
$lblTitle.Font = New-Object System.Drawing.Font("Microsoft Sans Serif", 16, [System.Drawing.FontStyle]::Bold)
$lblTitle.TextAlign = "MiddleCenter"

# Control Panel button
$btnControlPanel = New-Object System.Windows.Forms.Button
$btnControlPanel.Location = New-Object System.Drawing.Point(50, 70)
$btnControlPanel.Size = New-Object System.Drawing.Size(300, 40)
$btnControlPanel.Text = "Open Control Panel"
$btnControlPanel.Font = New-Object System.Drawing.Font("Microsoft Sans Serif", 10)
$btnControlPanel.Add_Click({
    try {
        & "$PSScriptRoot\ControlPanel.ps1"
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Error launching Control Panel: $($_.Exception.Message)", "Error")
    }
})

# Configuration button
$btnConfiguration = New-Object System.Windows.Forms.Button
$btnConfiguration.Location = New-Object System.Drawing.Point(50, 120)
$btnConfiguration.Size = New-Object System.Drawing.Size(300, 40)
$btnConfiguration.Text = "Configuration & Paths"
$btnConfiguration.Font = New-Object System.Drawing.Font("Microsoft Sans Serif", 10)
$btnConfiguration.Add_Click({
    try {
        & "$PSScriptRoot\ConfigEditor.ps1"
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Error launching Configuration: $($_.Exception.Message)", "Error")
    }
})

# Installer button
$btnInstaller = New-Object System.Windows.Forms.Button
$btnInstaller.Location = New-Object System.Drawing.Point(50, 170)
$btnInstaller.Size = New-Object System.Drawing.Size(300, 40)
$btnInstaller.Text = "Service Installer & Manager"
$btnInstaller.Font = New-Object System.Drawing.Font("Microsoft Sans Serif", 10)
$btnInstaller.Add_Click({
    try {
        # Check if running as administrator
        $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
        $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        
        if (-not $isAdmin) {
            $result = [System.Windows.Forms.MessageBox]::Show("The installer requires administrator privileges. Would you like to restart as administrator?", "Administrator Required", "YesNo", "Question")
            if ($result -eq "Yes") {
                Start-Process PowerShell -ArgumentList "-ExecutionPolicy Bypass -File `"$PSScriptRoot\Installer.ps1`"" -Verb RunAs
            }
        } else {
            & "$PSScriptRoot\Installer.ps1"
        }
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Error launching Installer: $($_.Exception.Message)", "Error")
    }
})

# Exit button
$btnExit = New-Object System.Windows.Forms.Button
$btnExit.Location = New-Object System.Drawing.Point(150, 220)
$btnExit.Size = New-Object System.Drawing.Size(100, 30)
$btnExit.Text = "Exit"
$btnExit.Add_Click({
    $launcherForm.Close()
})

# Add controls to form
$launcherForm.Controls.AddRange(@(
    $lblTitle, $btnControlPanel, $btnConfiguration, $btnInstaller, $btnExit
))

# Show the form
[void]$launcherForm.ShowDialog()