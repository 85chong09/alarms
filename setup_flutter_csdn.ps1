$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Flutter Environment Configuration"
Write-Host "Based on CSDN Article"
Write-Host "========================================"
Write-Host ""

# Configuration based on CSDN article
$flutterPath = "D:\flutter\bin"
$pubHostedUrl = "https://pub.flutter-io.cn"
$flutterStorageBaseUrl = "https://storage.flutter-io.cn"

Write-Host "Configuration based on CSDN article:"
Write-Host "FLUTTER_STORAGE_BASE_URL: $flutterStorageBaseUrl"
Write-Host "PUB_HOSTED_URL: $pubHostedUrl"
Write-Host "Flutter bin path: $flutterPath"
Write-Host ""

Write-Host "========================================"
Write-Host "Step 1: Configuring Environment Variables"
Write-Host "========================================"
Write-Host ""

# Get current user PATH
$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
Write-Host "Current User PATH:"
Write-Host $currentPath
Write-Host ""

# Check if Flutter is already in PATH
if ($currentPath -like "*$flutterPath*") {
    Write-Host "Flutter path is already in User PATH"
} else {
    Write-Host "Adding Flutter path to User PATH..."
    $newPath = $currentPath
    if (-not $newPath.EndsWith(";")) {
        $newPath += ";"
    }
    $newPath += $flutterPath
    
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    Write-Host "Flutter path added to User PATH"
}
Write-Host ""

# Configure FLUTTER_STORAGE_BASE_URL (based on CSDN article)
Write-Host "Setting FLUTTER_STORAGE_BASE_URL (CSDN recommended)..."
[Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", $flutterStorageBaseUrl, "User")
Write-Host "FLUTTER_STORAGE_BASE_URL = $flutterStorageBaseUrl"
Write-Host ""

# Configure PUB_HOSTED_URL (based on CSDN article)
Write-Host "Setting PUB_HOSTED_URL (CSDN recommended)..."
[Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", $pubHostedUrl, "User")
Write-Host "PUB_HOSTED_URL = $pubHostedUrl"
Write-Host ""

# Also set for current session
$env:FLUTTER_STORAGE_BASE_URL = $flutterStorageBaseUrl
$env:PUB_HOSTED_URL = $pubHostedUrl

Write-Host "========================================"
Write-Host "Step 2: Verification"
Write-Host "========================================"
Write-Host ""

$verifyPath = [Environment]::GetEnvironmentVariable("Path", "User")
$verifyFlutterUrl = [Environment]::GetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "User")
$verifyPubUrl = [Environment]::GetEnvironmentVariable("PUB_HOSTED_URL", "User")

Write-Host "PATH contains D:\flutter\bin: $($verifyPath -like '*D:\flutter\bin*')"
Write-Host "FLUTTER_STORAGE_BASE_URL: $verifyFlutterUrl"
Write-Host "PUB_HOSTED_URL: $verifyPubUrl"
Write-Host ""

if (($verifyPath -like '*D:\flutter\bin*') -and ($verifyFlutterUrl -eq $flutterStorageBaseUrl) -and ($verifyPubUrl -eq $pubHostedUrl)) {
    Write-Host "SUCCESS: All environment variables are configured correctly (CSDN recommended)!"
} else {
    Write-Host "WARNING: Some environment variables may need reconfiguration"
}
Write-Host ""

Write-Host "========================================"
Write-Host "Configuration Complete!"
Write-Host "========================================"
Write-Host ""
Write-Host "IMPORTANT: Please follow these steps CAREFULLY:"
Write-Host ""
Write-Host "1. Close ALL PowerShell and Command Prompt windows"
Write-Host "   - This ensures environment variables are refreshed"
Write-Host ""
Write-Host "2. Open a NEW PowerShell window"
Write-Host "   - Do NOT use the same window"
Write-Host ""
Write-Host "3. Verify environment variables in new window:"
Write-Host "   Run: echo `$env:FLUTTER_STORAGE_BASE_URL"
Write-Host "   Run: echo `$env:PUB_HOSTED_URL"
Write-Host ""
Write-Host "   You should see:"
Write-Host "   FLUTTER_STORAGE_BASE_URL: $flutterStorageBaseUrl"
Write-Host "   PUB_HOSTED_URL: $pubHostedUrl"
Write-Host ""
Write-Host "4. Try to download Dart SDK:"
Write-Host "   Run: flutter --version"
Write-Host ""
Write-Host "   This should download Dart SDK from: $flutterStorageBaseUrl"
Write-Host ""
Write-Host "5. If successful, run Flutter Doctor:"
Write-Host "   Run: flutter doctor -v"
Write-Host ""
Write-Host "6. Then navigate to your project and test:"
Write-Host "   cd D:\alarms\alarms"
Write-Host "   flutter pub get"
Write-Host "   flutter test"
Write-Host "   flutter build apk --release"
Write-Host ""
Write-Host "========================================"
Write-Host "Troubleshooting (if still fails)"
Write-Host "========================================"
Write-Host ""
Write-Host "If you still get 'Unable to update Dart SDK' errors:"
Write-Host ""
Write-Host "Option A: Try different mirror sources"
Write-Host "   - Tsinghua: https://mirrors.tuna.tsinghua.edu.cn/flutter"
Write-Host "   - USTC: https://mirrors.ustc.edu.cn/flutter"
Write-Host "   - SJTU: https://mirrors.sjtug.sjtu.edu.cn/flutter"
Write-Host ""
Write-Host "Option B: Manual download Dart SDK"
Write-Host "   - Run: .\download_dart_sdk.ps1"
Write-Host ""
Write-Host "Option C: Check network connection"
Write-Host "   - Test-NetConnection -ComputerName storage.flutter-io.cn -Port 443"
Write-Host ""
