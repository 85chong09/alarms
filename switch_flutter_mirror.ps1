$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Flutter Mirror Source Switcher"
Write-Host "========================================"
Write-Host ""
Write-Host "Please select a mirror source:"
Write-Host "1. Tsinghua University (Recommended)"
Write-Host "   - FLUTTER_STORAGE_BASE_URL: https://mirrors.tuna.tsinghua.edu.cn/flutter"
Write-Host "   - PUB_HOSTED_URL: https://pub.flutter-io.cn"
Write-Host ""
Write-Host "2. University of Science and Technology of China"
Write-Host "   - FLUTTER_STORAGE_BASE_URL: https://mirrors.ustc.edu.cn/flutter"
Write-Host "   - PUB_HOSTED_URL: https://pub.flutter-io.cn"
Write-Host ""
Write-Host "3. Shanghai Jiao Tong University"
Write-Host "   - FLUTTER_STORAGE_BASE_URL: https://mirrors.sjtug.sjtu.edu.cn/flutter"
Write-Host "   - PUB_HOSTED_URL: https://pub.flutter-io.cn"
Write-Host ""
Write-Host "4. Custom Mirror Source"
Write-Host ""

$selection = Read-Host "Please enter your choice (1-4)"

$flutterStorageUrl = ""
$pubHostedUrl = "https://pub.flutter-io.cn"

switch ($selection) {
    "1" {
        $flutterStorageUrl = "https://mirrors.tuna.tsinghua.edu.cn/flutter"
        $pubHostedUrl = "https://pub.flutter-io.cn"
    }
    "2" {
        $flutterStorageUrl = "https://mirrors.ustc.edu.cn/flutter"
        $pubHostedUrl = "https://pub.flutter-io.cn"
    }
    "3" {
        $flutterStorageUrl = "https://mirrors.sjtug.sjtu.edu.cn/flutter"
        $pubHostedUrl = "https://pub.flutter-io.cn"
    }
    "4" {
        $flutterStorageUrl = Read-Host "Please enter FLUTTER_STORAGE_BASE_URL (e.g., https://mirrors.example.com/flutter)"
        $pubHostedUrl = Read-Host "Please enter PUB_HOSTED_URL (e.g., https://pub.flutter-io.cn)"
    }
    default {
        Write-Host "Invalid selection, using Tsinghua University mirror by default."
        $flutterStorageUrl = "https://mirrors.tuna.tsinghua.edu.cn/flutter"
        $pubHostedUrl = "https://pub.flutter-io.cn"
    }
}

Write-Host ""
Write-Host "========================================"
Write-Host "Configuring Mirror Sources..."
Write-Host "========================================"
Write-Host ""
Write-Host "FLUTTER_STORAGE_BASE_URL: $flutterStorageUrl"
Write-Host "PUB_HOSTED_URL: $pubHostedUrl"
Write-Host ""

# Set environment variables
Write-Host "Setting environment variables for USER scope..."
[Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", $flutterStorageUrl, "User")
[Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", $pubHostedUrl, "User")

# Also set for current session
$env:FLUTTER_STORAGE_BASE_URL = $flutterStorageUrl
$env:PUB_HOSTED_URL = $pubHostedUrl

Write-Host ""
Write-Host "========================================"
Write-Host "Configuration Complete!"
Write-Host "========================================"
Write-Host ""
Write-Host "IMPORTANT: Please follow these steps:"
Write-Host "1. Close ALL PowerShell and Command Prompt windows"
Write-Host "2. Open a NEW PowerShell window"
Write-Host "3. Run the following commands to verify:"
Write-Host ""
Write-Host "   # Check environment variables"
Write-Host "   echo `$env:FLUTTER_STORAGE_BASE_URL"
Write-Host "   echo `$env:PUB_HOSTED_URL"
Write-Host ""
Write-Host "   # Test network connection to mirror"
Write-Host "   Test-NetConnection -ComputerName $($flutterStorageUrl -replace 'https://' -replace '/.*','') -Port 443"
Write-Host ""
Write-Host "   # Try to download Dart SDK again"
Write-Host "   flutter --version"
Write-Host ""
