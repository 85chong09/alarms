$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Flutter APK Build Verification"
Write-Host "========================================"
Write-Host ""

# Configuration
$projectRoot = "D:\alarms\alarms"
$apkOutputDir = Join-Path $projectRoot "build\app\outputs\flutter-apk"
$apkFileName = "app-release.apk"
$apkPath = Join-Path $apkOutputDir $apkFileName
$metadataPath = Join-Path $apkOutputDir "output-metadata.json"

Write-Host "Step 1: Checking basic configuration..."
Write-Host "Project root: $projectRoot"
Write-Host "APK output directory: $apkOutputDir"
Write-Host "Expected APK file: $apkPath"
Write-Host ""

Write-Host "========================================"
Write-Host "Step 2: Checking if APK file exists"
Write-Host "========================================"
Write-Host ""

if (Test-Path $apkPath) {
    Write-Host "✅ SUCCESS: APK file found!"
    Write-Host ""
    
    $apkInfo = Get-Item $apkPath
    
    Write-Host "APK File Details:"
    Write-Host "  File name:      $($apkInfo.Name)"
    Write-Host "  Full path:      $($apkInfo.FullName)"
    Write-Host "  File size:      $([math]::Round($apkInfo.Length / 1KB, 2)) KB"
    Write-Host "  File size:      $([math]::Round($apkInfo.Length / 1MB, 2)) MB"
    Write-Host "  Created:        $($apkInfo.CreationTime)"
    Write-Host "  Last modified:  $($apkInfo.LastWriteTime)"
    Write-Host "  Attributes:     $($apkInfo.Attributes)"
    Write-Host ""
} else {
    Write-Host "❌ ERROR: APK file NOT found!"
    Write-Host ""
    Write-Host "Expected location: $apkPath"
    Write-Host ""
    Write-Host "Possible reasons:"
    Write-Host "  1. Build command was not executed"
    Write-Host "  2. Build failed with errors"
    Write-Host "  3. APK was generated with different name"
    Write-Host ""
    
    # Check if output directory exists
    if (Test-Path $apkOutputDir) {
        Write-Host "APK output directory exists. Checking contents..."
        $files = Get-ChildItem $apkOutputDir
        if ($files.Count -gt 0) {
            Write-Host "Files found in $apkOutputDir :"
            foreach ($file in $files) {
                Write-Host "  - $($file.Name) ($([math]::Round($file.Length / 1KB, 2)) KB)"
            }
        } else {
            Write-Host "Output directory is empty."
        }
    } else {
        Write-Host "APK output directory does NOT exist."
        Write-Host "Please run: flutter build apk --release"
    }
    
    Write-Host ""
    Write-Host "Please run the build command first:"
    Write-Host "  cd D:\alarms\alarms"
    Write-Host "  flutter build apk --release"
    Write-Host ""
    
    exit 1
}

Write-Host "========================================"
Write-Host "Step 3: Checking build metadata"
Write-Host "========================================"
Write-Host ""

if (Test-Path $metadataPath) {
    Write-Host "✅ Build metadata file found!"
    Write-Host ""
    
    try {
        $metadata = Get-Content $metadataPath | ConvertFrom-Json
        
        Write-Host "Build Metadata:"
        Write-Host "  Version:           $($metadata.version)"
        Write-Host "  Application ID:    $($metadata.applicationId)"
        Write-Host "  Variant:           $($metadata.variantName)"
        
        if ($metadata.elements -and $metadata.elements.Count -gt 0) {
            $element = $metadata.elements[0]
            Write-Host "  Version Code:      $($element.versionCode)"
            Write-Host "  Version Name:      $($element.versionName)"
            Write-Host "  Output File:       $($element.outputFile)"
        }
        
        Write-Host ""
    } catch {
        Write-Host "⚠️ Warning: Could not parse metadata file: $_"
        Write-Host ""
    }
} else {
    Write-Host "⚠️ Warning: Build metadata file not found"
    Write-Host "Expected: $metadataPath"
    Write-Host "This is not critical, but may indicate an incomplete build."
    Write-Host ""
}

Write-Host "========================================"
Write-Host "Step 4: Checking other build artifacts"
Write-Host "========================================"
Write-Host ""

# Check for other files in output directory
$otherFiles = Get-ChildItem $apkOutputDir -ErrorAction SilentlyContinue
if ($otherFiles) {
    Write-Host "All files in APK output directory:"
    foreach ($file in $otherFiles) {
        $sizeMB = [math]::Round($file.Length / 1MB, 2)
        $sizeKB = [math]::Round($file.Length / 1KB, 2)
        
        if ($sizeMB -gt 0) {
            Write-Host "  📦 $($file.Name) ($sizeMB MB)"
        } else {
            Write-Host "  📄 $($file.Name) ($sizeKB KB)"
        }
    }
}
Write-Host ""

Write-Host "========================================"
Write-Host "Step 5: Project structure verification"
Write-Host "========================================"
Write-Host ""

# Check key project directories
$keyDirs = @(
    @{ Path = $projectRoot; Name = "Project Root" },
    @{ Path = (Join-Path $projectRoot "lib"); Name = "Lib Directory" },
    @{ Path = (Join-Path $projectRoot "build"); Name = "Build Directory" },
    @{ Path = (Join-Path $projectRoot "android"); Name = "Android Directory" }
)

foreach ($dir in $keyDirs) {
    if (Test-Path $dir.Path) {
        Write-Host "✅ $($dir.Name): $($dir.Path)"
    } else {
        Write-Host "❌ $($dir.Name): NOT FOUND at $($dir.Path)"
    }
}
Write-Host ""

Write-Host "========================================"
Write-Host "Step 6: Installation and testing guide"
Write-Host "========================================"
Write-Host ""

Write-Host "To install and test the APK:"
Write-Host ""

Write-Host "Option A: Using USB connection (recommended for testing)"
Write-Host "  1. Connect Android device via USB"
Write-Host "  2. Enable USB debugging on device"
Write-Host "  3. Run: adb install `"$apkPath`""
Write-Host "  4. Or run: flutter install (from project directory)"
Write-Host ""

Write-Host "Option B: Transfer to device manually"
Write-Host "  1. Copy APK file to Android device"
Write-Host "  2. Use file manager to find APK"
Write-Host "  3. Tap to install (may need to enable unknown sources)"
Write-Host "  4. Open app after installation"
Write-Host ""

Write-Host "Option C: Run directly from Flutter"
Write-Host "  cd D:\alarms\alarms"
Write-Host "  flutter run --release"
Write-Host ""

Write-Host "========================================"
Write-Host "Verification Summary"
Write-Host "========================================"
Write-Host ""

Write-Host "✅ APK Build Status: SUCCESS"
Write-Host ""
Write-Host "📦 APK File: $apkPath"
Write-Host "📊 APK Size: $([math]::Round($apkInfo.Length / 1MB, 2)) MB"
Write-Host "🕐 Build Time: $($apkInfo.LastWriteTime)"
Write-Host ""
Write-Host "🎉 Your Flutter Android app has been successfully built!"
Write-Host ""

Write-Host "========================================"
Write-Host "Next Steps"
Write-Host "========================================"
Write-Host ""
Write-Host "1. Test the APK on an Android device"
Write-Host "2. Check for any issues or bugs"
Write-Host "3. Distribute to users (if ready)"
Write-Host ""
Write-Host "For release:"
Write-Host "- Ensure APK is properly signed"
Write-Host "- Consider app bundle (AAB) for Google Play Store"
Write-Host "- Run: flutter build appbundle --release"
Write-Host ""
