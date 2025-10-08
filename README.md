# Local Server Control Panel

A PowerShell-based GUI control panel for managing MariaDB, Apache, Nginx, and multiple PHP versions on Windows.

## Features

- **Service Management**: Start, stop, and restart MariaDB, Apache, and Nginx services
- **Web Server Conflict Prevention**: Ensures only one web server (Apache or Nginx) runs at a time
- **Multiple PHP Versions**: Support for multiple PHP versions with easy switching
- **Service Installation**: Install and configure services with proper Windows service registration
- **Configuration Management**: Easy path configuration and auto-detection
- **GUI Interface**: User-friendly Windows Forms interface

## Components

### 1. Launcher.ps1
Main entry point that provides access to all other components.

### 2. ControlPanel.ps1
Main control panel for managing services:
- Start/Stop/Restart MariaDB
- Start/Stop/Restart Apache with PHP version selection
- Start/Stop/Restart Nginx with PHP version selection
- Real-time status monitoring
- Conflict prevention between Apache and Nginx

### 3. ConfigEditor.ps1
Configuration management tool:
- Set paths for MariaDB, Apache, Nginx, and PHP
- Manage PHP versions
- Auto-detect installation paths
- Test path validity
- Browse for directories

### 4. Installer.ps1
Service installation and management:
- Install/uninstall MariaDB as Windows service
- Install/uninstall Apache as Windows service
- Register/unregister Nginx as Windows service (requires NSSM)
- Check PHP version installations
- Download information for manual installations

### 5. config.json
Configuration file storing all paths and settings.

## Quick Start

### Option 1: Local Binary Setup (Recommended)
1. **Run Quick Setup Helper**:
   ```powershell
   .\QuickSetup.ps1 -ShowInfo
   ```

2. **Copy from XAMPP** (if you have XAMPP installed):
   ```powershell
   .\QuickSetup.ps1 -CopyFromXAMPP
   ```

3. **Or Download Manually**:
   - See `SETUP_GUIDE.md` for detailed instructions
   - Extract binaries to `bin\` subfolders

### Option 2: System-Wide Installation
1. **Run the Launcher**:
   ```powershell
   .\Launcher.ps1
   ```

2. **Configure Paths** (for system installations):
   - Click "Configuration & Paths"
   - Set paths to your system installations
   - Use "Auto-Detect Paths" or manually set paths
   - Click "Test Paths" to verify
   - Save configuration

### Both Options:
3. **Install Services** (optional, requires admin):
   - Click "Service Installer & Manager"
   - Install MariaDB and Apache services
   - Register Nginx service (requires NSSM)

4. **Use Control Panel**:
   - Click "Open Control Panel"
   - Start/stop services as needed
   - Select PHP version when starting web servers

## Installation Requirements

### Manual Downloads Required:
- **MariaDB**: Download from https://mariadb.org/download/
- **Apache**: Download from https://httpd.apache.org/download.cgi
- **Nginx**: Download from http://nginx.org/en/download.html
- **PHP**: Download versions from https://windows.php.net/download/
- **NSSM** (for Nginx service): Download from https://nssm.cc/download

### Recommended Easy Setup:
- **XAMPP**: Download from https://www.apachefriends.org/download.html
  - Includes Apache, MariaDB, and PHP in one package
  - After installation, just configure paths in the control panel

## Directory Structure

### Local Binary Structure (Current Setup):
```
LOCAL SERVER\
├── bin\                   # All server binaries (portable)
│   ├── mariadb\          # MariaDB binaries
│   │   ├── mysqld.exe
│   │   ├── mysql.exe
│   │   └── ... (other files)
│   ├── apache\           # Apache binaries  
│   │   ├── httpd.exe
│   │   ├── conf\
│   │   └── ... (other files)
│   ├── nginx\            # Nginx binaries
│   │   ├── nginx.exe
│   │   ├── conf\
│   │   └── ... (other files)
│   └── php\              # Multiple PHP versions
│       ├── 7.4\
│       ├── 8.0\
│       ├── 8.1\
│       ├── 8.2\
│       └── 8.3\
├── ControlPanel.ps1      # Main control panel
├── ConfigEditor.ps1      # Configuration editor
├── Installer.ps1         # Service installer
├── Launcher.ps1          # Application launcher
├── QuickSetup.ps1        # Setup helper script
├── SETUP_GUIDE.md        # Detailed setup instructions
└── config.json           # Configuration file (uses relative paths)
```

### Alternative Paths (Also Supported):
```
C:\xampp\
├── apache\bin\          # Apache executables
├── mysql\bin\           # MariaDB executables
└── php\                 # PHP (if using XAMPP)

C:\nginx\                # Nginx installation
C:\php\                  # Multiple PHP versions (system-wide)
```

## Configuration

### PHP Versions Setup:
1. Download PHP versions from https://windows.php.net/download/
2. Extract each version to `C:\php\{version}` (e.g., `C:\php\8.2\`)
3. Ensure each directory contains `php.exe`
4. Use Configuration Editor to add versions

### Service Installation:
- **MariaDB**: Can be installed as Windows service
- **Apache**: Can be installed as Windows service
- **Nginx**: Requires NSSM (Non-Sucking Service Manager) for service registration

## Usage

### Starting Services:
1. **MariaDB**: Can be started independently
2. **Web Server**: Choose either Apache OR Nginx (not both)
3. **PHP Version**: Select desired PHP version when starting web server

### Conflict Prevention:
The control panel prevents running Apache and Nginx simultaneously:
- Starting Apache when Nginx is running will show an error
- Starting Nginx when Apache is running will show an error
- Stop one before starting the other

### PHP Version Switching:
- Each web server start allows PHP version selection
- PHP version is applied to the selected web server
- Current PHP version is saved in configuration

## Troubleshooting

### Common Issues:

1. **"Service not found" errors**:
   - Run the Installer as administrator
   - Install the required services

2. **"Executable not found" errors**:
   - Check paths in Configuration Editor
   - Use "Test Paths" feature
   - Verify software is installed

3. **Permission errors**:
   - Run PowerShell as administrator
   - Check Windows Execution Policy: `Set-ExecutionPolicy RemoteSigned`

4. **NSSM required for Nginx**:
   - Download NSSM from https://nssm.cc/download
   - Extract and place `nssm.exe` in system PATH

### Checking Service Status:
Use Windows Services manager (services.msc) to check service status:
- MySQL (MariaDB)
- Apache2.4 (Apache)
- Nginx (if registered with NSSM)

## PowerShell Execution Policy

If you get execution policy errors, run this as administrator:
```powershell
Set-ExecutionPolicy RemoteSigned
```

## Security Notes

- Services can be configured to run as specific users
- Default configurations may need adjustment for production use
- Consider firewall rules for web servers
- Secure MariaDB installation (remove test databases, set root password)

## Customization

### Adding New PHP Versions:
1. Download and extract PHP version
2. Place in `C:\php\{version}\`
3. Use Configuration Editor to add to list

### Changing Default Paths:
1. Open Configuration Editor
2. Browse to new paths
3. Save configuration
4. Restart control panel

### Custom Service Names:
Edit the PowerShell scripts to change service names if needed.

## Support

For issues:
1. Check paths in Configuration Editor
2. Verify software installations
3. Check Windows Event Logs for service errors
4. Ensure PowerShell execution policy allows script execution

## Version Information

This control panel supports:
- Windows 10/11
- PowerShell 5.1+
- .NET Framework (for Windows Forms)
- MariaDB 10.x
- Apache 2.4.x
- Nginx 1.x
- PHP 7.4+ (multiple versions)