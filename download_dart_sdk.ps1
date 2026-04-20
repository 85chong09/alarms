$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Flutter Dart SDK Manual Downloader"
Write-Host "========================================"
Write-Host ""

# Configuration
$flutterRoot = "D:\flutter"
$cacheDir = Join-Path $flutterRoot "bin\cache"
$engineStampPath = Join-Path $cacheDir "engine.stamp"
$engineDartSdkStampPath = Join-Path $cacheDir "engine-dart-sdk.stamp"

# Mirror sources
$mirrorSources = @(
    @{
        Name = "Tsinghua University"
        BaseUrl = "https://mirrors.tuna.tsinghua.edu.cn/flutter"
    },
    @{
        Name = "University of Science and Technology of China"
        BaseUrl = "https://mirrors.ustc.edu.cn/flutter"
    },
    @{
        Name = "Shanghai Jiao Tong University"
        BaseUrl = "https://mirrors.sjtug.sjtu.edu.cn/flutter"
    }
)

Write-Host "Step 1: Checking configuration..."
Write-Host "Flutter root: $flutterRoot"
Write-Host "Cache directory: $cacheDir"
Write-Host ""

# Check if Flutter directory exists
if (-not (Test-Path $flutterRoot)) {
    Write-Host "ERROR: Flutter directory not found at: $flutterRoot"
    Write-Host "Please make sure Flutter is installed correctly."
    exit 1
}

# Check engine.stamp
if (-not (Test-Path $engineStampPath)) {
    Write-Host "ERROR: engine.stamp not found at: $engineStampPath"
    Write-Host "Please make sure Flutter is initialized correctly."
    exit 1
}

# Get engine version
$engineVersion = Get-Content $engineStampPath -Raw
$engineVersion = $engineVersion.Trim()
Write-Host "Engine version: $engineVersion"
Write-Host ""

# Display mirror options
Write-Host "Step 2: Selecting mirror source..."
Write-Host "Available mirror sources:"
for ($i = 0; $i -lt $mirrorSources.Count; $i++) {
    Write-Host "$($i + 1). $($mirrorSources[$i].Name)"
    Write-Host "   URL: $($mirrorSources[$i].BaseUrl)"
    Write-Host ""
}

# Let user select mirror
$selection = Read-Host "Please select a mirror source (1-$($mirrorSources.Count), default: 1)"
if ([string]::IsNullOrEmpty($selection) -or $selection -lt 1 -or $selection -gt $mirrorSources.Count) {
    $selection = 1
}

$selectedMirror = $mirrorSources[$selection - 1]
$baseUrl = $selectedMirror.BaseUrl
Write-Host "Selected mirror: $($selectedMirror.Name)"
Write-Host "Base URL: $baseUrl"
Write-Host ""

# Build download URL
$dartSdkUrl = "$baseUrl/flutter_infra_release/flutter/$engineVersion/dart-sdk-windows-x64.zip"
Write-Host "Step 3: Building download URL..."
Write-Host "Dart SDK URL: $dartSdkUrl"
Write-Host ""

# Set download paths
$downloadPath = Join-Path $cacheDir "dart-sdk.zip"
$extractPath = Join-Path $cacheDir "dart-sdk"
$tempExtractPath = Join-Path $cacheDir "dart-sdk-temp"

Write-Host "Step 4: Downloading Dart SDK..."
Write-Host "Download path: $downloadPath"
Write-Host "Extract path: $extractPath"
Write-Host ""

# Download Dart SDK
try {
    Write-Host "Starting download... (this may take several minutes)"
    Write-Host "Please wait..."
    Write-Host ""
    
    # Use WebClient for better progress tracking (though PowerShell 5 doesn't show progress)
    $webClient = New-Object System.Net.WebClient
    $webClient.DownloadFile($dartSdkUrl, $downloadPath)
    
    Write-Host "Download completed successfully!"
    Write-Host ""
} catch {
    Write-Host "ERROR: Download failed!"
    Write-Host "Error message: $_"
    Write-Host ""
    Write-Host "Possible solutions:"
    Write-Host "1. Try a different mirror source"
    Write-Host "2. Check your network connection"
    Write-Host "3. Check if you need a proxy"
    Write-Host "4. Try manual download (see instructions below)"
    Write-Host ""
    
    # Display manual download instructions
    Write-Host "========================================"
    Write-Host "Manual Download Instructions"
    Write-Host "========================================"
    Write-Host ""
    Write-Host "If automatic download fails, please follow these steps:"
    Write-Host ""
    Write-Host "1. Open your browser and go to:"
    Write-Host "   $baseUrl/flutter_infra_release/flutter/$engineVersion/"
    Write-Host ""
    Write-Host "2. Download the file:"
    Write-Host "   dart-sdk-windows-x64.zip"
    Write-Host ""
    Write-Host "3. After download, move the file to:"
    Write-Host "   $cacheDir\dart-sdk.zip"
    Write-Host ""
    Write-Host "4. Then run this script again, or run the extraction manually:"
    Write-Host "   - Extract dart-sdk.zip to $cacheDir"
    Write-Host "   - You should have $cacheDir\dart-sdk\bin\dart.exe"
    Write-Host ""
    Write-Host "5. Create the engine-dart-sdk.stamp file:"
    Write-Host "   - Copy $cacheDir\engine.stamp"
    Write-Host "   - Rename the copy to engine-dart-sdk.stamp"
    Write-Host ""
    
    exit 1
}

# Verify download
if (-not (Test-Path $downloadPath)) {
    Write-Host "ERROR: Downloaded file not found!"
    exit 1
}

# Get file size
$fileInfo = Get-Item $downloadPath
$fileSizeMB = [math]::Round($fileInfo.Length / 1MB, 2)
Write-Host "Downloaded file size: $fileSizeMB MB"
Write-Host ""

# Step 5: Extract Dart SDK
Write-Host "Step 5: Extracting Dart SDK..."
Write-Host "This may take a few minutes..."
Write-Host ""

# Clean up old extraction if exists
if (Test-Path $extractPath) {
    Write-Host "Removing old dart-sdk directory..."
    Remove-Item $extractPath -Recurse -Force -ErrorAction SilentlyContinue
}

if (Test-Path $tempExtractPath) {
    Remove-Item $tempExtractPath -Recurse -Force -ErrorAction SilentlyContinue
}

# Extract the zip file
try {
    Write-Host "Extracting files..."
    
    # Use Expand-Archive for PowerShell 5+
    Expand-Archive -Path $downloadPath -DestinationPath $tempExtractPath -Force
    
    Write-Host "Extraction completed!"
    Write-Host ""
} catch {
    Write-Host "ERROR: Extraction failed!"
    Write-Host "Error message: $_"
    Write-Host ""
    Write-Host "Please try extracting manually:"
    Write-Host "1. Open File Explorer"
    Write-Host "2. Go to: $cacheDir"
    Write-Host "3. Right-click on dart-sdk.zip"
    Write-Host "4. Select 'Extract All...'"
    Write-Host "5. Extract to: $cacheDir"
    Write-Host "6. Make sure you have: $cacheDir\dart-sdk\bin\dart.exe"
    Write-Host ""
    
    exit 1
}

# Check what was extracted
$extractedItems = Get-ChildItem $tempExtractPath
Write-Host "Extracted items:"
foreach ($item in $extractedItems) {
    Write-Host "  - $($item.Name)"
}
Write-Host ""

# Sometimes the zip contains a 'dart-sdk' folder, sometimes it doesn't
$dartSdkInnerPath = Join-Path $tempExtractPath "dart-sdk"
if (Test-Path $dartSdkInnerPath) {
    Write-Host "Found dart-sdk folder inside extracted files..."
    Move-Item -Path $dartSdkInnerPath -Destination $extractPath -Force
} else {
    Write-Host "No dart-sdk folder, assuming contents are dart-sdk..."
    Move-Item -Path $tempExtractPath -Destination $extractPath -Force
}

# Clean up temp folder
if (Test-Path $tempExtractPath) {
    Remove-Item $tempExtractPath -Recurse -Force -ErrorAction SilentlyContinue
}

# Verify extraction
$dartExePath = Join-Path $extractPath "bin\dart.exe"
if (Test-Path $dartExePath) {
    Write-Host "SUCCESS: Dart SDK extracted correctly!"
    Write-Host "Dart.exe found at: $dartExePath"
} else {
    Write-Host "WARNING: Could not find dart.exe at expected location"
    Write-Host "Expected: $dartExePath"
    Write-Host "Please verify the extraction was correct."
}
Write-Host ""

# Step 6: Create engine-dart-sdk.stamp file
Write-Host "Step 6: Creating engine-dart-sdk.stamp file..."

try {
    # Copy engine.stamp to engine-dart-sdk.stamp
    Copy-Item -Path $engineStampPath -Destination $engineDartSdkStampPath -Force
    
    Write-Host "engine-dart-sdk.stamp created successfully!"
    Write-Host ""
} catch {
    Write-Host "ERROR: Failed to create engine-dart-sdk.stamp!"
    Write-Host "Error message: $_"
    Write-Host ""
    Write-Host "Please create it manually:"
    Write-Host "1. Open File Explorer"
    Write-Host "2. Go to: $cacheDir"
    Write-Host "3. Copy the file: engine.stamp"
    Write-Host "4. Paste it in the same folder"
    Write-Host "5. Rename the copy to: engine-dart-sdk.stamp"
    Write-Host ""
}

# Verify stamp files
Write-Host "Step 7: Verifying configuration..."
Write-Host ""

if (Test-Path $engineStampPath) {
    $v1 = Get-Content $engineStampPath -Raw
    $v1 = $v1.Trim()
    Write-Host "engine.stamp: $v1"
} else {
    Write-Host "ERROR: engine.stamp not found!"
}

if (Test-Path $engineDartSdkStampPath) {
    $v2 = Get-Content $engineDartSdkStampPath -Raw
    $v2 = $v2.Trim()
    Write-Host "engine-dart-sdk.stamp: $v2"
} else {
    Write-Host "ERROR: engine-dart-sdk.stamp not found!"
}

if (Test-Path $dartExePath) {
    Write-Host "dart.exe: Found at $dartExePath"
} else {
    Write-Host "ERROR: dart.exe not found!"
}
Write-Host ""

# Step 8: Clean up
Write-Host "Step 8: Cleaning up..."
if (Test-Path $downloadPath) {
    $cleanup = Read-Host "Do you want to delete the downloaded zip file? (Y/N, default: Y)"
    if ([string]::IsNullOrEmpty($cleanup) -or $cleanup -eq "Y" -or $cleanup -eq "y") {
        Remove-Item $downloadPath -Force
        Write-Host "Downloaded zip file deleted."
    } else {
        Write-Host "Downloaded zip file kept at: $downloadPath"
    }
}
Write-Host ""

# Final summary
Write-Host "========================================"
Write-Host "Installation Complete!"
Write-Host "========================================"
Write-Host ""
Write-Host "Summary:"
Write-Host "1. Dart SDK downloaded from: $($selectedMirror.Name)"
Write-Host "2. Dart SDK installed to: $extractPath"
Write-Host "3. engine-dart-sdk.stamp created"
Write-Host ""
Write-Host "========================================"
Write-Host "NEXT STEPS"
Write-Host "========================================"
Write-Host ""
Write-Host "IMPORTANT: Please follow these steps carefully:"
Write-Host ""
Write-Host "1. Close ALL PowerShell and Command Prompt windows"
Write-Host "   - This ensures environment variables are refreshed"
Write-Host ""
Write-Host "2. Open a NEW PowerShell window"
Write-Host "   - Do NOT use the same window"
Write-Host ""
Write-Host "3. Verify Flutter is working:"
Write-Host "   Run: flutter --version"
Write-Host ""
Write-Host "   You should see something like:"
Write-Host "   Flutter 3.x.x (channel stable, ...)"
Write-Host "   Framework revision ..."
Write-Host "   Engine revision ..."
Write-Host "   Dart version ..."
Write-Host ""
Write-Host "4. If successful, run Flutter Doctor:"
Write-Host "   Run: flutter doctor -v"
Write-Host ""
Write-Host "5. Then navigate to your project and test:"
Write-Host "   cd D:\alarms\alarms"
Write-Host "   flutter pub get"
Write-Host "   flutter test"
Write-Host "   flutter build apk --release"
Write-Host ""
Write-Host "========================================"
Write-Host "Troubleshooting"
Write-Host "========================================"
Write-Host ""
Write-Host "If you still get 'Unable to update Dart SDK' errors:"
Write-Host ""
Write-Host "1. Make sure you're using a NEW terminal window"
Write-Host ""
Write-Host "2. Check if both stamp files exist and are identical:"
Write-Host "   Location: $cacheDir"
Write-Host "   Files: engine.stamp and engine-dart-sdk.stamp"
Write-Host ""
Write-Host "3. Check if Dart SDK is complete:"
Write-Host "   Location: $extractPath"
Write-Host "   Check for: bin\dart.exe"
Write-Host ""
Write-Host "4. Try running with explicit paths:"
Write-Host "   & 'D:\flutter\bin\flutter.bat' --version"
Write-Host ""
