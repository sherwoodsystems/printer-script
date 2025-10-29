# Print Brain Installation Script
# Usage: Run this script on a fresh Windows machine to set up the print-brain service
# Can be run directly from GitHub:
# iwr -useb https://raw.githubusercontent.com/YOUR-USERNAME/YOUR-REPO/main/print-brain/install.ps1 | iex

<#
.SYNOPSIS
    Installs print-brain label printing service on Windows
.DESCRIPTION
    - Installs Chocolatey package manager
    - Installs Python 3 and PDFtoPrinter
    - Clones/downloads print-brain files
    - Installs Python dependencies
    - Sets up output directory
    - Configures service
.PARAMETER Port
    Port for the service (default: 3001)
.PARAMETER LabelSize
    Default label size: 3x1, 102x51mm, or 4x6.25 (default: 3x1)
.PARAMETER OutputDir
    Directory for generated PDFs (default: C:\labels)
.PARAMETER InstallDir
    Installation directory (default: C:\print-brain)
.PARAMETER GitHubRepo
    GitHub repository URL (default: auto-detect from script source)
.EXAMPLE
    .\install.ps1
.EXAMPLE
    .\install.ps1 -Port 3002 -LabelSize "102x51mm"
#>

param(
    [int]$Port = 3001,
    [ValidateSet("3x1", "102x51mm", "4x6.25")]
    [string]$LabelSize = "3x1",
    [string]$OutputDir = "C:\labels",
    [string]$InstallDir = "C:\print-brain",
    [string]$GitHubRepo = ""
)

$ErrorActionPreference = "Stop"

# Color output functions
function Write-Info { param($msg) Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Success { param($msg) Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Fail { param($msg) Write-Host "[ERROR] $msg" -ForegroundColor Red }

Write-Host @"

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║           Print Brain Installation Script                ║
║           Label Printing Service for Windows             ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

Write-Info "Configuration:"
Write-Host "  Port:        $Port" -ForegroundColor White
Write-Host "  Label Size:  $LabelSize" -ForegroundColor White
Write-Host "  Output Dir:  $OutputDir" -ForegroundColor White
Write-Host "  Install Dir: $InstallDir" -ForegroundColor White
Write-Host ""

# Check if running as administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Fail "This script requires administrator privileges!"
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Yellow
    exit 1
}

# Step 1: Install Chocolatey
Write-Info "Checking for Chocolatey package manager..."
$chocoPath = Get-Command choco -ErrorAction SilentlyContinue
if ($null -eq $chocoPath) {
    Write-Info "Installing Chocolatey..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
    try {
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        $env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')
        Write-Success "Chocolatey installed"
    } catch {
        Write-Fail "Failed to install Chocolatey: $_"
        exit 1
    }
} else {
    Write-Success "Chocolatey already installed"
}

# Step 2: Install Python 3
Write-Info "Checking for Python 3..."
$pythonPath = Get-Command python -ErrorAction SilentlyContinue
if ($null -eq $pythonPath) {
    Write-Info "Installing Python 3 via Chocolatey..."
    try {
        choco install -y python3
        $env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')
        Write-Success "Python 3 installed"
    } catch {
        Write-Fail "Failed to install Python: $_"
        exit 1
    }
} else {
    $pythonVersion = & python --version 2>&1
    Write-Success "Python already installed: $pythonVersion"
}

# Step 3: Install PDFtoPrinter
Write-Info "Checking for PDFtoPrinter..."
$pdfToPrinterPath = Get-Command PDFtoPrinter -ErrorAction SilentlyContinue
if ($null -eq $pdfToPrinterPath) {
    Write-Info "Installing PDFtoPrinter via Chocolatey..."
    try {
        choco install -y pdftoprinter
        $env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')
        Write-Success "PDFtoPrinter installed"
    } catch {
        Write-Fail "Failed to install PDFtoPrinter: $_"
        exit 1
    }
} else {
    Write-Success "PDFtoPrinter already installed"
}

# Step 4: Create installation directory
Write-Info "Creating installation directory: $InstallDir"
try {
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Write-Success "Installation directory ready"
} catch {
    Write-Fail "Failed to create installation directory: $_"
    exit 1
}

# Step 5: Download/Copy application files
Write-Info "Setting up application files..."

# Check if we're running from a cloned repo
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$appPySource = Join-Path $scriptDir "app.py"
$requirementsTxtSource = Join-Path $scriptDir "requirements.txt"

if (Test-Path $appPySource) {
    Write-Info "Copying files from local repository..."
    Copy-Item $appPySource -Destination $InstallDir -Force
    Copy-Item $requirementsTxtSource -Destination $InstallDir -Force
    Write-Success "Files copied from local directory"
} elseif ($GitHubRepo -ne "") {
    Write-Info "Downloading files from GitHub: $GitHubRepo"
    $rawBase = $GitHubRepo -replace 'github.com', 'raw.githubusercontent.com' -replace '/blob/', '/'
    try {
        Invoke-WebRequest -Uri "$rawBase/app.py" -OutFile "$InstallDir\app.py"
        Invoke-WebRequest -Uri "$rawBase/requirements.txt" -OutFile "$InstallDir\requirements.txt"
        Write-Success "Files downloaded from GitHub"
    } catch {
        Write-Fail "Failed to download from GitHub: $_"
        Write-Info "Please manually copy app.py and requirements.txt to $InstallDir"
        exit 1
    }
} else {
    Write-Warn "No source files found and no GitHub repo specified"
    Write-Info "Please manually copy app.py and requirements.txt to $InstallDir"
    Write-Info "Then run: cd $InstallDir; python -m pip install -r requirements.txt"
    Write-Info "Then run: python app.py"
    exit 0
}

# Step 6: Install Python dependencies
Write-Info "Installing Python dependencies..."
try {
    Set-Location $InstallDir
    & python -m pip install --upgrade pip --quiet
    & python -m pip install -r requirements.txt --quiet
    Write-Success "Python dependencies installed"
} catch {
    Write-Fail "Failed to install Python dependencies: $_"
    exit 1
}

# Step 7: Create output directory
Write-Info "Creating output directory: $OutputDir"
try {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
    Write-Success "Output directory ready"
} catch {
    Write-Fail "Failed to create output directory: $_"
    exit 1
}

# Step 8: Create run script
Write-Info "Creating run script..."
$runScript = @"
# Run Print Brain Service
`$env:PORT = "$Port"
`$env:OUTPUT_DIR = "$OutputDir"
`$env:LABEL_SIZE = "$LabelSize"

Write-Host "Starting Print Brain Service..." -ForegroundColor Green
Write-Host "  Port:       $Port" -ForegroundColor Cyan
Write-Host "  Label Size: $LabelSize" -ForegroundColor Cyan
Write-Host "  Output Dir: $OutputDir" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press Ctrl+C to stop the service" -ForegroundColor Yellow
Write-Host ""

Set-Location "$InstallDir"
python app.py
"@

$runScriptPath = Join-Path $InstallDir "run.ps1"
Set-Content -Path $runScriptPath -Value $runScript
Write-Success "Run script created: $runScriptPath"

# Step 9: Create Windows Task Scheduler entry (optional)
Write-Host ""
$createTask = Read-Host "Would you like to create a Windows scheduled task to run at startup? (y/n)"
if ($createTask -eq 'y' -or $createTask -eq 'Y') {
    Write-Info "Creating scheduled task..."
    try {
        $taskName = "PrintBrainService"
        $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File `"$runScriptPath`""
        $trigger = New-ScheduledTaskTrigger -AtStartup
        $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
        
        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
        Write-Success "Scheduled task created: $taskName"
        Write-Info "The service will start automatically at system boot"
    } catch {
        Write-Warn "Failed to create scheduled task: $_"
        Write-Info "You can manually run the service using: $runScriptPath"
    }
}

# Step 10: Summary and next steps
Write-Host ""
Write-Host @"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║              Installation Complete! 🎉                    ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
"@ -ForegroundColor Green

Write-Host ""
Write-Host "Installation Summary:" -ForegroundColor Cyan
Write-Host "  ✓ Chocolatey installed" -ForegroundColor Green
Write-Host "  ✓ Python 3 installed" -ForegroundColor Green
Write-Host "  ✓ PDFtoPrinter installed" -ForegroundColor Green
Write-Host "  ✓ Application files ready" -ForegroundColor Green
Write-Host "  ✓ Python dependencies installed" -ForegroundColor Green
Write-Host "  ✓ Directories created" -ForegroundColor Green
Write-Host ""

Write-Host "To start the service now:" -ForegroundColor Yellow
Write-Host "  cd $InstallDir" -ForegroundColor White
Write-Host "  .\run.ps1" -ForegroundColor White
Write-Host ""

Write-Host "Or use PowerShell:" -ForegroundColor Yellow
Write-Host "  cd $InstallDir" -ForegroundColor White
Write-Host "  `$env:PORT='$Port'; `$env:LABEL_SIZE='$LabelSize'; python app.py" -ForegroundColor White
Write-Host ""

Write-Host "Service will be available at:" -ForegroundColor Yellow
Write-Host "  http://localhost:$Port" -ForegroundColor White
Write-Host "  http://<your-ip>:$Port" -ForegroundColor White
Write-Host ""

Write-Host "Configuration:" -ForegroundColor Yellow
Write-Host "  Port:        $Port (via `$env:PORT)" -ForegroundColor White
Write-Host "  Label Size:  $LabelSize (via `$env:LABEL_SIZE)" -ForegroundColor White
Write-Host "  Output Dir:  $OutputDir (via `$env:OUTPUT_DIR)" -ForegroundColor White
Write-Host ""

Write-Host "For different instances (e.g., multiple printers):" -ForegroundColor Yellow
Write-Host "  .\install.ps1 -Port 3002 -LabelSize '102x51mm'" -ForegroundColor White
Write-Host ""

# Offer to start now
$startNow = Read-Host "Would you like to start the service now? (y/n)"
if ($startNow -eq 'y' -or $startNow -eq 'Y') {
    Write-Info "Starting Print Brain Service..."
    Write-Host ""
    Set-Location $InstallDir
    $env:PORT = $Port
    $env:OUTPUT_DIR = $OutputDir
    $env:LABEL_SIZE = $LabelSize
    & python app.py
}

