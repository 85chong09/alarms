$ErrorActionPreference = "Stop"

$flutterRoot = "D:\flutter"
$cacheDir = Join-Path $flutterRoot "bin\cache"
$engineStampPath = Join-Path $cacheDir "engine.stamp"
$engineDartSdkStampPath = Join-Path $cacheDir "engine-dart-sdk.stamp"

Write-Host "Checking Flutter SDK configuration..."
Write-Host "Cache directory: $cacheDir"

if (-not (Test-Path $engineStampPath)) {
    Write-Host "ERROR: engine.stamp not found at $engineStampPath"
    exit 1
}

$engineVersion = Get-Content $engineStampPath -Raw
$engineVersion = $engineVersion.Trim()
Write-Host "engine.stamp version: $engineVersion"

$createNew = $false
$updateExisting = $false

if (-not (Test-Path $engineDartSdkStampPath)) {
    Write-Host "engine-dart-sdk.stamp does not exist - will create it"
    $createNew = $true
} else {
    $dartSdkVersion = Get-Content $engineDartSdkStampPath -Raw
    $dartSdkVersion = $dartSdkVersion.Trim()
    Write-Host "engine-dart-sdk.stamp version: $dartSdkVersion"
    
    if ($engineVersion -ne $dartSdkVersion) {
        Write-Host "Versions differ - will update engine-dart-sdk.stamp"
        $updateExisting = $true
    } else {
        Write-Host "Versions match - no action needed"
    }
}

if ($createNew -or $updateExisting) {
    Write-Host "Writing engine-dart-sdk.stamp..."
    try {
        [System.IO.File]::WriteAllText($engineDartSdkStampPath, $engineVersion + "`n", [System.Text.Encoding]::ASCII)
        Write-Host "Successfully wrote engine-dart-sdk.stamp"
        
        $verifyVersion = Get-Content $engineDartSdkStampPath -Raw
        $verifyVersion = $verifyVersion.Trim()
        Write-Host "Verified engine-dart-sdk.stamp: $verifyVersion"
        
        if ($verifyVersion -eq $engineVersion) {
            Write-Host "SUCCESS: Fix applied correctly!"
            Write-Host ""
            Write-Host "Next steps:"
            Write-Host "1. Close this terminal"
            Write-Host "2. Open a new PowerShell or Command Prompt window"
            Write-Host "3. Run: flutter --version"
            Write-Host "4. If that works, run: flutter pub get"
        } else {
            Write-Host "ERROR: Verification failed"
        }
    } catch {
        Write-Host "ERROR: Failed to write engine-dart-sdk.stamp"
        Write-Host $_.Exception.Message
    }
}

Write-Host ""
Write-Host "Done!"
