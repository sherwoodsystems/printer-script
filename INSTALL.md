# Print Brain - Quick Installation Guide

## One-Command Installation

### From GitHub (Recommended)
Run this single command in PowerShell **as Administrator**:

```powershell
iwr -useb https://raw.githubusercontent.com/YOUR-USERNAME/YOUR-REPO/main/print-brain/install.ps1 | iex
```

**Replace** `YOUR-USERNAME/YOUR-REPO` with your actual GitHub repository path.

### From Local Files
If you've already cloned the repository:

```powershell
cd path\to\print-farm\print-brain
.\install.ps1
```

## What Gets Installed

The installation script will:

1. ✅ Install **Chocolatey** package manager (if not present)
2. ✅ Install **Python 3** (if not present)
3. ✅ Install **PDFtoPrinter** (if not present)
4. ✅ Download/copy application files to `C:\print-brain`
5. ✅ Install Python dependencies (Flask, ReportLab, etc.)
6. ✅ Create output directory at `C:\labels`
7. ✅ Create a convenient run script
8. ✅ Optionally set up Windows scheduled task for auto-start

## Custom Installation

Install with custom settings:

```powershell
# For a second printer (medium white labels)
.\install.ps1 -Port 3002 -LabelSize "102x51mm"

# For a third printer (large shipping labels)
.\install.ps1 -Port 3003 -LabelSize "4x6.25"

# Custom installation directory
.\install.ps1 -InstallDir "D:\print-services\printer1" -OutputDir "D:\labels"
```

### Available Parameters

| Parameter | Default | Options | Description |
|-----------|---------|---------|-------------|
| `-Port` | `3001` | Any port number | Port for Flask service |
| `-LabelSize` | `3x1` | `3x1`, `102x51mm`, `4x6.25` | Default label size |
| `-OutputDir` | `C:\labels` | Any path | PDF output directory |
| `-InstallDir` | `C:\print-brain` | Any path | Installation directory |
| `-GitHubRepo` | (auto) | GitHub URL | Repository to download from |

## Starting the Service

### Option 1: Use the run script
```powershell
cd C:\print-brain
.\run.ps1
```

### Option 2: Run directly
```powershell
cd C:\print-brain
$env:PORT = "3001"
$env:LABEL_SIZE = "3x1"
python app.py
```

### Option 3: Windows Scheduled Task
If you selected this during installation, the service will start automatically at system boot.

## Multiple Printers Setup

To set up multiple printers on the same machine:

```powershell
# Small green labels (3x1)
.\install.ps1 -Port 3001 -LabelSize "3x1" -InstallDir "C:\print-brain-small"

# Medium white labels (102x51mm)
.\install.ps1 -Port 3002 -LabelSize "102x51mm" -InstallDir "C:\print-brain-medium"

# Large shipping labels (4x6.25)
.\install.ps1 -Port 3003 -LabelSize "4x6.25" -InstallDir "C:\print-brain-large"
```

Each instance will run independently on its own port.

## Verification

After installation, verify the service is working:

```powershell
# Test the service
curl http://localhost:3001
```

You should see JSON response with service status:
```json
{
  "status": "running",
  "defaultLabelSize": "3x1",
  "printingAvailable": true,
  "defaultPrinter": "Your Printer Name",
  "supportedSizes": ["3x1", "102x51mm", "4x6.25"]
}
```

## Troubleshooting

### "Cannot be loaded because running scripts is disabled"
Run PowerShell as Administrator and execute:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Chocolatey installation fails
1. Ensure you're running PowerShell as Administrator
2. Check your internet connection
3. Try downloading the script and running locally

### Python not found after installation
Close and reopen PowerShell to refresh the PATH environment variable.

### PDFtoPrinter not found
Verify installation:
```powershell
choco list --local-only pdftoprinter
```

If not found, install manually:
```powershell
choco install -y pdftoprinter
```

## Requirements

- **Windows 7 or later** (Windows 10/11 recommended)
- **PowerShell 3.0 or later**
- **Internet connection** (for downloading packages)
- **Administrator privileges**

## Uninstallation

To remove Print Brain:

```powershell
# Remove scheduled task (if created)
Unregister-ScheduledTask -TaskName "PrintBrainService" -Confirm:$false

# Remove installation directory
Remove-Item -Path "C:\print-brain" -Recurse -Force

# Remove output directory (optional)
Remove-Item -Path "C:\labels" -Recurse -Force

# Uninstall packages (optional)
choco uninstall -y python3 pdftoprinter
```

## Next Steps

After installation:

1. Configure your frontend to point to this print-brain instance
2. Test label generation: `POST http://localhost:3001/generate`
3. Set up multiple instances if you have multiple printers
4. Configure Windows Firewall if accessing from other machines

## Support

For issues or questions, check the main repository README or create an issue on GitHub.

