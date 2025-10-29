# Print Brain - Label Printing Service

A lightweight Python Flask service for generating and printing labels on Windows.

## 🚀 Quick Start

### One-Command Installation

Open PowerShell **as Administrator** and run:

```powershell
iwr -useb https://raw.githubusercontent.com/YOUR-USERNAME/YOUR-REPO/main/print-brain/install.ps1 | iex
```

**Replace** `YOUR-USERNAME/YOUR-REPO` with your actual GitHub repository path.

That's it! The installer will:
- ✅ Install Chocolatey, Python 3, and PDFtoPrinter
- ✅ Set up the application
- ✅ Install all dependencies
- ✅ Create necessary directories
- ✅ Optionally configure auto-start

See [INSTALL.md](./INSTALL.md) for detailed installation options.

## 📋 Requirements

- **Windows 7 or later** (Windows 10/11 recommended)
- **PowerShell 3.0+**
- **Administrator privileges**
- **Internet connection** (for initial setup)

## 🎯 Features

- **PDF Label Generation**: Creates landscape-oriented labels with bold, auto-sized text
- **Multiple Label Sizes**:
  - 3" x 1" (Small Green labels)
  - 102mm x 51mm (Medium White labels)
  - 4" x 6.25" (Large Shipping labels)
- **Automatic Printing**: Uses PDFtoPrinter for reliable, silent printing
- **REST API**: Simple JSON API for label generation and printing
- **Multi-instance Support**: Run multiple instances for different printers

## 🔧 Manual Installation

If you prefer to install manually:

```powershell
# Install Chocolatey
Set-ExecutionPolicy Bypass -Scope Process -Force
iwr https://community.chocolatey.org/install.ps1 -UseBasicParsing | iex

# Install dependencies
choco install -y python3 pdftoprinter

# Install Python packages
pip install -r requirements.txt

# Run the service
$env:PORT = "3001"
$env:LABEL_SIZE = "3x1"
python app.py
```

## 📡 API Endpoints

### GET /
Health check and service information.

```json
{
  "status": "running",
  "defaultLabelSize": "3x1",
  "printingAvailable": true,
  "defaultPrinter": "Your Printer Name",
  "supportedSizes": ["3x1", "102x51mm", "4x6.25"]
}
```

### POST /generate
Generate a PDF label and optionally print it.

**Request:**
```json
{
  "data": {
    "content": "Label text here"
  },
  "labelSize": "3x1",
  "copies": 1,
  "print": true
}
```

**Response:**
```json
{
  "ok": true,
  "labelSize": "3x1",
  "file": "label_3x1_20250129-143052-123456.pdf",
  "url": "http://localhost:3001/files/label_3x1_20250129-143052-123456.pdf",
  "print": {
    "success": true,
    "method": "pdftoprinter",
    "message": "Sent to printer via PDFtoPrinter",
    "printer": "Your Printer Name"
  }
}
```

### GET /files/{filename}
Download a generated PDF file.

### GET /printer
Get printer information and capabilities.

### POST /test-print
Generate and print a test label.

## ⚙️ Configuration

Configure via environment variables:

```powershell
$env:PORT = "3001"                    # Service port (default: 3001)
$env:OUTPUT_DIR = "C:\labels"         # PDF output directory
$env:LABEL_SIZE = "3x1"               # Default label size
$env:PDFTOPRINTER_PRINTER = "Name"    # Specific printer name (optional)
```

## 🖨️ Multiple Printers

To set up multiple printers on one machine:

```powershell
# Small printer
.\install.ps1 -Port 3001 -LabelSize "3x1" -InstallDir "C:\print-brain-small"

# Medium printer
.\install.ps1 -Port 3002 -LabelSize "102x51mm" -InstallDir "C:\print-brain-medium"

# Large printer
.\install.ps1 -Port 3003 -LabelSize "4x6.25" -InstallDir "C:\print-brain-large"
```

Each instance runs independently on its own port.

## 🐛 Troubleshooting

### PowerShell execution policy error
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Python not found
Close and reopen PowerShell to refresh the PATH.

### PDFtoPrinter not printing
1. Verify PDFtoPrinter is installed: `choco list --local-only pdftoprinter`
2. Check default printer: `Get-WmiObject -Query "SELECT * FROM Win32_Printer WHERE Default = TRUE"`
3. Test with specific printer: `$env:PDFTOPRINTER_PRINTER = "PrinterName"`

### Labels printing with wrong orientation
PDFtoPrinter automatically selects paper source by PDF size. Ensure your printer driver is configured correctly.

## 📁 Project Structure

```
print-brain/
├── app.py                 # Main Flask application
├── requirements.txt       # Python dependencies
├── install.ps1           # One-command installer
├── powershell-setup.ps   # Legacy setup script
├── INSTALL.md            # Detailed installation guide
├── QUICKSTART.txt        # Quick reference
└── README.md             # This file
```

## 🔗 Dependencies

### System Dependencies
- **Python 3** - Programming language runtime
- **PDFtoPrinter** - Silent PDF printing utility
- **Chocolatey** - Windows package manager (for easy installation)

### Python Packages
- **Flask** - Web framework
- **Flask-CORS** - CORS support
- **ReportLab** - PDF generation
- **pywin32** - Windows API access (for fallback printing)

## 🤝 Integration

### Frontend Integration

Point your frontend to the print-brain service:

```javascript
const response = await fetch('http://printer-host:3001/generate', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    data: { content: 'My Label Text' },
    labelSize: '3x1',
    print: true,
    copies: 1
  })
});
```

### SvelteKit Example

See the `print-farm-frontend` project for a complete SvelteKit integration example.

## 📝 License

See the main repository for license information.

## 🆘 Support

For issues or questions:
1. Check [INSTALL.md](./INSTALL.md) for detailed troubleshooting
2. Review [QUICKSTART.txt](./QUICKSTART.txt) for common commands
3. Create an issue on GitHub

## 🎯 Related Projects

- **print-farm-frontend** - SvelteKit web UI for the print farm system
- **print-router** - Traffic router for multiple printer instances

