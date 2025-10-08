# Local Server Setup Guide
# How to set up binaries in the current folder structure

## Folder Structure

The control panel now uses the following local folder structure:

```
LOCAL SERVER\
├── bin\
│   ├── mariadb\           # MariaDB binaries
│   │   ├── mysqld.exe
│   │   ├── mysql.exe
│   │   ├── mysqladmin.exe
│   │   └── ... (other MariaDB files)
│   │
│   ├── apache\            # Apache binaries
│   │   ├── httpd.exe
│   │   ├── conf\          # Configuration files
│   │   ├── htdocs\        # Web root
│   │   └── ... (other Apache files)
│   │
│   ├── nginx\             # Nginx binaries
│   │   ├── nginx.exe
│   │   ├── conf\          # Configuration files
│   │   ├── html\          # Web root
│   │   └── ... (other Nginx files)
│   │
│   └── php\               # PHP versions
│       ├── 7.4\
│       │   ├── php.exe
│       │   ├── php.ini
│       │   └── ... (PHP 7.4 files)
│       ├── 8.0\
│       ├── 8.1\
│       ├── 8.2\
│       └── 8.3\
│
├── ControlPanel.ps1       # Main control panel
├── ConfigEditor.ps1       # Configuration editor
├── Installer.ps1          # Service installer
├── Launcher.ps1           # Application launcher
└── config.json            # Configuration file
```

## Quick Setup Options

### Option 1: Download and Extract Manually

1. **MariaDB**:
   - Download from: https://mariadb.org/download/
   - Extract to: `LOCAL SERVER\bin\mariadb\`
   - Key files needed: `mysqld.exe`, `mysql.exe`, `mysqladmin.exe`

2. **Apache**:
   - Download from: https://httpd.apache.org/download.cgi
   - Extract to: `LOCAL SERVER\bin\apache\`
   - Key files needed: `httpd.exe`, `conf\httpd.conf`

3. **Nginx**:
   - Download from: http://nginx.org/en/download.html
   - Extract to: `LOCAL SERVER\bin\nginx\`
   - Key files needed: `nginx.exe`, `conf\nginx.conf`

4. **PHP Versions**:
   - Download from: https://windows.php.net/download/
   - Extract each version to: `LOCAL SERVER\bin\php\{version}\`
   - Example: PHP 8.2 goes to `LOCAL SERVER\bin\php\8.2\`

### Option 2: Copy from Existing XAMPP Installation

If you have XAMPP installed, you can copy the binaries:

```powershell
# Run this in PowerShell from the LOCAL SERVER directory

# Copy MariaDB
Copy-Item "C:\xampp\mysql\*" -Destination ".\bin\mariadb\" -Recurse -Force

# Copy Apache
Copy-Item "C:\xampp\apache\*" -Destination ".\bin\apache\" -Recurse -Force

# Copy PHP (if using XAMPP's PHP)
Copy-Item "C:\xampp\php\*" -Destination ".\bin\php\8.2\" -Recurse -Force
```

### Option 3: Use Portable Versions

Download portable versions that don't require installation:
- **PortableApps**: https://portableapps.com/
- **WinNMP**: https://winnmp.wtriple.com/
- **XAMPP Portable**: Available from Apache Friends

## Configuration

After placing the binaries:

1. **Run the Configuration Editor**:
   ```
   Double-click: Start Control Panel.bat
   Click: "Configuration & Paths"
   ```

2. **Verify Paths**:
   - The paths should automatically be set to the local `bin` folders
   - Click "Test Paths" to verify all executables are found

3. **Add PHP Versions**:
   - Add any additional PHP versions you've installed
   - Set your preferred default PHP version

## Service Installation (Optional)

For better integration with Windows:

1. **Run as Administrator**:
   ```
   Right-click: Start Control Panel.bat
   Select: "Run as administrator"
   ```

2. **Install Services**:
   - Click "Service Installer & Manager"
   - Install MariaDB and Apache services
   - Register Nginx service (requires NSSM)

## Benefits of Local Structure

✅ **Portable**: Entire setup contained in one folder
✅ **No System Changes**: Doesn't modify system-wide settings
✅ **Easy Backup**: Just zip the entire LOCAL SERVER folder
✅ **Multiple Environments**: Can have multiple LOCAL SERVER folders
✅ **Version Control**: Can track changes to your local server setup

## Usage Examples

### Starting Development Environment
1. Start MariaDB
2. Select PHP version (e.g., 8.2)
3. Start Apache or Nginx
4. Access your site at http://localhost

### Switching PHP Versions
1. Stop current web server
2. Select different PHP version
3. Start web server again

### Creating Backup
1. Stop all services
2. Copy entire "LOCAL SERVER" folder
3. Restore by copying back and running control panel

## Troubleshooting

### Common Issues:

1. **"Executable not found"**:
   - Check that files are in correct `bin` subfolders
   - Verify file permissions (should be executable)

2. **"Access denied"**:
   - Run as administrator for service operations
   - Check Windows Defender/antivirus settings

3. **"Port already in use"**:
   - Stop other web servers/databases
   - Check Task Manager for running processes

4. **PHP not working**:
   - Ensure php.exe is in the PHP version folder
   - Check that php.ini exists (copy from php.ini-development)

### Checking Setup:

Use the built-in "Test Paths" feature in Configuration Editor to verify:
- ✅ MariaDB: mysqld.exe found
- ✅ Apache: httpd.exe found  
- ✅ Nginx: nginx.exe found
- ✅ PHP 8.2: php.exe found
- ✅ PHP 8.1: php.exe found

## Advanced Configuration

### Custom Ports
Edit configuration files to use different ports:
- **Apache**: `bin\apache\conf\httpd.conf` (Listen 8080)
- **Nginx**: `bin\nginx\conf\nginx.conf` (listen 8080)
- **MariaDB**: `bin\mariadb\my.ini` (port=3307)

### Multiple Instances
Create multiple LOCAL SERVER folders for different projects:
```
Project1-SERVER\
Project2-SERVER\
Project3-SERVER\
```

Each can have different PHP versions and configurations.

This setup gives you complete control over your development environment while keeping everything contained and portable!