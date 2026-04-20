
$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Flutter Environment Setup (Admin Required)"
Write-Host "Based on CSDN Article Recommendations"
Write-Host "========================================"
Write-Host ""

# Check if running as administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "WARNING: This script should be run as Administrator!"
    Write-Host ""
    Write-Host "Please follow these steps:"
    Write-Host "1. Right-click on PowerShell"
    Write-Host "2. Select 'Run as Administrator'"
    Write-Host "3. Then run this script again"
    Write-Host ""
    $response = Read-Host "Do you want to continue anyway? (Y/N)"
    if ($response -ne "Y" -and $response -ne "y") {
        Write-Host "Script aborted. Please run as Administrator."
        exit 1
    }
} else {
    Write-Host "Running with Administrator privileges - OK!"
}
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
Write-Host "Step 1: Configuring User Environment Variables"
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
    
    try {
        [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
        Write-Host "SUCCESS: Flutter path added to User PATH"
    } catch {
        Write-Host "ERROR: Failed to set PATH: $_"
    }
}
Write-Host ""

# Configure FLUTTER_STORAGE_BASE_URL (based on CSDN article)
Write-Host "Setting FLUTTER_STORAGE_BASE_URL (CSDN recommended)..."
try {
    [Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", $flutterStorageBaseUrl, "User")
    Write-Host "SUCCESS: FLUTTER_STORAGE_BASE_URL = $flutterStorageBaseUrl"
} catch {
    Write-Host "ERROR: Failed to set FLUTTER_STORAGE_BASE_URL: $_"
}
Write-Host ""

# Configure PUB_HOSTED_URL (based on CSDN article)
Write-Host "Setting PUB_HOSTED_URL (CSDN recommended)..."
try {
    [Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", $pubHostedUrl, "User")
    Write-Host "SUCCESS: PUB_HOSTED_URL = $pubHostedUrl"
} catch {
    Write-Host "ERROR: Failed to set PUB_HOSTED_URL: $_"
}
Write-Host ""

Write-Host "========================================"
Write-Host "Step 2: Configuring System Environment Variables (Optional)"
Write-Host "========================================"
Write-Host ""

$setSystem = Read-Host "Do you want to set system-wide environment variables? (Y/N, default: N)"
if ($setSystem -eq "Y" -or $setSystem -eq "y") {
    Write-Host ""
    Write-Host "Setting system-wide environment variables..."
    
    # System PATH
    $systemPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    if ($systemPath -notlike "*$flutterPath*") {
        $newSystemPath = $systemPath
        if (-not $newSystemPath.EndsWith(";")) {
            $newSystemPath += ";"
        }
        $newSystemPath += $flutterPath
        
        try {
            [Environment]::SetEnvironmentVariable("Path", $newSystemPath, "Machine")
            Write-Host "SUCCESS: Flutter path added to System PATH"
        } catch {
            Write-Host "ERROR: Failed to set System PATH: $_"
        }
    } else {
        Write-Host "Flutter path is already in System PATH"
    }
    
    # System FLUTTER_STORAGE_BASE_URL
    try {
        [Environment]::SetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", $flutterStorageBaseUrl, "Machine")
        Write-Host "SUCCESS: System FLUTTER_STORAGE_BASE_URL set"
    } catch {
        Write-Host "ERROR: Failed to set System FLUTTER_STORAGE_BASE_URL: $_"
    }
    
    # System PUB_HOSTED_URL
    try {
        [Environment]::SetEnvironmentVariable("PUB_HOSTED_URL", $pubHostedUrl, "Machine")
        Write-Host "SUCCESS: System PUB_HOSTED_URL set"
    } catch {
        Write-Host "ERROR: Failed to set System PUB_HOSTED_URL: $_"
    }
} else {
    Write-Host "Skipping system-wide environment variables (user-only)"
}
Write-Host ""

Write-Host "========================================"
Write-Host "Step 3: Verification"
Write-Host "========================================"
Write-Host ""

# Verify user variables
$verifyPath = [Environment]::GetEnvironmentVariable("Path", "User")
$verifyFlutterUrl = [Environment]::GetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "User")
$verifyPubUrl = [Environment]::GetEnvironmentVariable("PUB_HOSTED_URL", "User")

Write-Host "User Environment Variables:"
Write-Host "  PATH contains D:\flutter\bin: $($verifyPath -like '*D:\flutter\bin*')"
Write-Host "  FLUTTER_STORAGE_BASE_URL: $verifyFlutterUrl"
Write-Host "  PUB_HOSTED_URL: $verifyPubUrl"
Write-Host ""

$allUserOk = ($verifyPath -like '*D:\flutter\bin*') -and ($verifyFlutterUrl -eq $flutterStorageBaseUrl) -and ($verifyPubUrl -eq $pubHostedUrl)

if ($allUserOk) {
    Write-Host "SUCCESS: All USER environment variables are configured correctly!"
} else {
    Write-Host "WARNING: Some USER environment variables may need reconfiguration"
}
Write-Host ""

# Verify system variables if set
if ($setSystem -eq "Y" -or $setSystem -eq "y") {
    $verifySystemPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $verifySystemFlutterUrl = [Environment]::GetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "Machine")
    $verifySystemPubUrl = [Environment]::GetEnvironmentVariable("PUB_HOSTED_URL", "Machine")
    
    Write-Host "System Environment Variables:"
    Write-Host "  PATH contains D:\flutter\bin: $($verifySystemPath -like '*D:\flutter\bin*')"
    Write-Host "  FLUTTER_STORAGE_BASE_URL: $verifySystemFlutterUrl"
    Write-Host "  PUB_HOSTED_URL: $verifySystemPubUrl"
    Write-Host ""
}

Write-Host "========================================"
Write-Host "Configuration Complete!"
Write-Host "========================================"
Write-Host ""
Write-Host "IMPORTANT: Please follow these steps CAREFULLY:"
Write-Host ""
Write-Host "1. Close ALL PowerShell and Command Prompt windows"
Write-Host "   - This ensures environment variables are refreshed"
Write-Host ""
Write-Host "2. Open a NEW PowerShell window (NOT as Administrator)"
Write-Host "   - Use a regular PowerShell window for daily use"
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
Write-Host "   - Run: .\download_dart_sdk.ps1 (as Administrator)"
Write-Host ""
Write-Host "Option C: Check network connection"
Write-Host "   - Test-NetConnection -ComputerName storage.flutter-io.cn -Port 443"
Write-Host ""
Write-Host "Option D: Restart your computer"
Write-Host "   - Sometimes a full restart is needed for environment variables to take effect"
Write-Host ""
