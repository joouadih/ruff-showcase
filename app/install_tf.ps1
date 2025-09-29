# Change to the directory of the script
Set-Location -Path $PSScriptRoot

# Set the TF version and base URL
$TF_VERSION = "2.5"
$URL = "https://github.com/am15h/tflite_flutter_plugin/releases/download/"
$TAG = "tf_$TF_VERSION"

$ANDROID_DIR = "android\app\src\main\jniLibs"
$ANDROID_LIB = "libtensorflowlite_c.so"

$ARM_DELEGATE = "libtensorflowlite_c_arm_delegate.so"
$ARM_64_DELEGATE = "libtensorflowlite_c_arm64_delegate.so"
$ARM = "libtensorflowlite_c_arm.so"
$ARM_64 = "libtensorflowlite_c_arm64.so"
$X86 = "libtensorflowlite_c_x86_delegate.so"
$X86_64 = "libtensorflowlite_c_x86_64_delegate.so"

# Default to no delegate
$useDelegate = $false

# Parse command-line argument
if ($args.Count -gt 0 -and $args[0] -eq "-d") {
    $useDelegate = $true
}

function Download-File {
    param (
        [string]$FileName,
        [string]$Arch
    )

    $fullUrl = "$URL$TAG/$FileName"
    Write-Host "Downloading $FileName from $fullUrl"

    $targetDir = Join-Path $ANDROID_DIR $Arch
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir | Out-Null
    }

    $tempFile = "$PSScriptRoot\$FileName"

    # Download the file
    Invoke-WebRequest -Uri $fullUrl -OutFile $tempFile

    # Move and rename the file
    $targetPath = Join-Path $targetDir $ANDROID_LIB
    Move-Item -Path $tempFile -Destination $targetPath -Force
}

# Download the appropriate files
if ($useDelegate) {
    Download-File -FileName $ARM_DELEGATE -Arch "armeabi-v7a"
    Download-File -FileName $ARM_64_DELEGATE -Arch "arm64-v8a"
} else {
    Download-File -FileName $ARM -Arch "armeabi-v7a"
    Download-File -FileName $ARM_64 -Arch "arm64-v8a"
}

Download-File -FileName $X86 -Arch "x86"
Download-File -FileName $X86_64 -Arch "x86_64"
