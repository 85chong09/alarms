$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Flutter Environment Variables Setup"
Write-Host "========================================"
Write-Host ""

$flutterPath = "D:\flutter\bin"
$flutterStorageUrl = "https://mirrors.tuna.tsinghua.edu.cn/flutter"
$pubHostedUrl = "https://pub.flutter-io.cn"

Write-Host "Step 1: Checking current PATH configuration..."
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
Write-Host "Current User PATH:"
Write-Host $userPath
Write-Host ""

Write-Host "Step 2: Checking if Flutter is in PATH..."
if ($userPath -like "*$flutterPath*") {
    Write-Host "Flutter path is already in User PATH"
} else {
    Write-Host "Flutter path is NOT in User PATH - adding it..."
    $newPath = $userPath
    if (-not $newPath.EndsWith(";")) {
        $newPath += ";"
    }
    $newPath += $flutterPath
    
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    Write-Host "Flutter path added to User PATH"
}
Write-Host ""

Write-Host "Step 3: Configuring Flutter mirror URLs..."

# Set FLUTTER_STORAGE_BASE_URL
[Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", $flutterStorageUrl, "User")
Write-Host "FLUTTER_STORAGE_BASE_URL set to: $flutterStorageUrl"

# Set PUB_HOSTED_URL
[Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", $pubHostedUrl, "User")
Write-Host "PUB_HOSTED_URL set to: $pubHostedUrl"
Write-Host ""

Write-Host "Step 4: Verifying configuration..."
$verifyPath = [Environment]::GetEnvironmentVariable("Path", "User")
$verifyFlutterUrl = [Environment]::GetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "User")
$verifyPubUrl = [Environment]::GetEnvironmentVariable("PUB_HOSTED_URL", "User")

Write-Host "PATH contains D:\flutter\bin: $($verifyPath -like '*D:\flutter\bin*')"
Write-Host "FLUTTER_STORAGE_BASE_URL: $verifyFlutterUrl"
Write-Host "PUB_HOSTED_URL: $verifyPubUrl"
Write-Host ""

Write-Host "========================================"
Write-Host "Configuration Complete!"
Write-Host "========================================"
Write-Host ""
Write-Host "IMPORTANT: Please follow these steps:"
Write-Host "1. Close ALL PowerShell and Command Prompt windows"
Write-Host "2. Open a NEW PowerShell window"
Write-Host "3. Run: flutter --version"
Write-Host "4. If that works, run: flutter doctor -v"
Write-Host "5. Then navigate to your project and run: flutter pub get"
Write-Host ""
Write-Host "Note: Environment variables only take effect in NEW terminal windows."
Write-Host ""
