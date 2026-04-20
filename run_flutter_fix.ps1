$ErrorActionPreference = "Continue"
$logFile = "d:\alarms\alarms\flutter_fix_log.txt"

Start-Transcript -Path $logFile -Append

Write-Host "========================================"
Write-Host "Flutter Fix Script - $(Get-Date)"
Write-Host "========================================"

$flutterRoot = "D:\flutter"
$cacheDir = Join-Path $flutterRoot "bin\cache"
$engineStampPath = Join-Path $cacheDir "engine.stamp"
$engineDartSdkStampPath = Join-Path $cacheDir "engine-dart-sdk.stamp"

Write-Host ""
Write-Host "Step 1: Checking stamp files..."
Write-Host "Cache directory: $cacheDir"

if (-not (Test-Path $engineStampPath)) {
    Write-Host "ERROR: engine.stamp not found at $engineStampPath"
    Stop-Transcript
    exit 1
}

$engineVersion = Get-Content $engineStampPath -Raw
$engineVersion = $engineVersion.Trim()
Write-Host "engine.stamp exists"
Write-Host "engine.stamp version: $engineVersion"

if (-not (Test-Path $engineDartSdkStampPath)) {
    Write-Host "engine-dart-sdk.stamp does NOT exist"
    Write-Host "Attempting to copy engine.stamp to engine-dart-sdk.stamp..."
    
    try {
        Copy-Item -Path $engineStampPath -Destination $engineDartSdkStampPath -Force
        Write-Host "Copy command executed"
    } catch {
        Write-Host "ERROR during copy: $_"
    }
} else {
    $dartSdkVersion = Get-Content $engineDartSdkStampPath -Raw
    $dartSdkVersion = $dartSdkVersion.Trim()
    Write-Host "engine-dart-sdk.stamp exists"
    Write-Host "engine-dart-sdk.stamp version: $dartSdkVersion"
    
    if ($engineVersion -ne $dartSdkVersion) {
        Write-Host "Versions differ - copying engine.stamp to engine-dart-sdk.stamp..."
        try {
            Copy-Item -Path $engineStampPath -Destination $engineDartSdkStampPath -Force
            Write-Host "Copy command executed"
        } catch {
            Write-Host "ERROR during copy: $_"
        }
    } else {
        Write-Host "Versions match - no action needed"
    }
}

Write-Host ""
Write-Host "Step 2: Verifying both files..."

if (Test-Path $engineStampPath) {
    $v1 = Get-Content $engineStampPath -Raw
    $v1 = $v1.Trim()
    Write-Host "engine.stamp: $v1"
} else {
    Write-Host "ERROR: engine.stamp no longer exists!"
}

if (Test-Path $engineDartSdkStampPath) {
    $v2 = Get-Content $engineDartSdkStampPath -Raw
    $v2 = $v2.Trim()
    Write-Host "engine-dart-sdk.stamp: $v2"
} else {
    Write-Host "ERROR: engine-dart-sdk.stamp still does not exist!"
}

Write-Host ""
Write-Host "Step 3: Checking environment variables..."
Write-Host "FLUTTER_STORAGE_BASE_URL: $([Environment]::GetEnvironmentVariable("FLUTTER_STORAGE_BASE_URL", "User"))"
Write-Host "PUB_HOSTED_URL: $([Environment]::GetEnvironmentVariable("PUB_HOSTED_URL", "User"))"

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
Write-Host "PATH contains flutter\bin: $($userPath -like '*D:\flutter\bin*')"

Write-Host ""
Write-Host "========================================"
Write-Host "Fix script completed - $(Get-Date)"
Write-Host "========================================"

Stop-Transcript
