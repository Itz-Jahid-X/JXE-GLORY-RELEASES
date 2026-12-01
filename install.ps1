$ErrorActionPreference = "Stop"

$Repo = "Itz-Jahid-X/JXE-GLORY-RELEASES"
$Asset = "jxe-glory-windows-x64.zip"
$DownloadUrl = "https://github.com/$Repo/releases/latest/download/$Asset"
$ChecksumUrl = "$DownloadUrl.sha256"

Write-Host "[JXE GLORY] Detecting environment..." -ForegroundColor Cyan
if (-not [Environment]::Is64BitOperatingSystem) {
    throw "Unsupported OS architecture. Windows x64 is required."
}

$InstallRoot = if ($env:JXE_INSTALL_DIR) { $env:JXE_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "JXE-GLORY" }
$BinDir = Join-Path $InstallRoot "bin"
New-Item -ItemType Directory -Path $BinDir -Force | Out-Null

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("jxe-glory-install-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TmpDir -Force | Out-Null

try {
    $ZipPath = Join-Path $TmpDir $Asset
    Write-Host "[JXE GLORY] Downloading $Asset..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $ZipPath -UseBasicParsing

    try {
        $ShaPath = Join-Path $TmpDir "$Asset.sha256"
        Invoke-WebRequest -Uri $ChecksumUrl -OutFile $ShaPath -UseBasicParsing
        $Expected = (Get-Content $ShaPath -Raw).Trim().Split()[0].ToUpperInvariant()
        $Actual = (Get-FileHash $ZipPath -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($Expected -and $Actual -ne $Expected) {
            throw "Checksum verification failed (expected $Expected, got $Actual)"
        }
        Write-Host "[JXE GLORY] SHA256 checksum verified." -ForegroundColor Green
    } catch {
        Write-Host "[JXE GLORY] Checksum file unavailable or skipped; continuing..." -ForegroundColor Yellow
    }

    Write-Host "[JXE GLORY] Installing to $BinDir..." -ForegroundColor Cyan
    Expand-Archive -Path $ZipPath -DestinationPath $BinDir -Force

    $ExePath = Join-Path $BinDir "JXEGLORY.exe"
    if (-not (Test-Path $ExePath)) {
        throw "Installation failed: JXEGLORY.exe not found in $BinDir"
    }

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $PathParts = if ($UserPath) { $UserPath.Split(";") | Where-Object { $_ } } else { @() }
    if ($PathParts -notcontains $BinDir) {
        $NewUserPath = (($PathParts + $BinDir) -join ";")
        [Environment]::SetEnvironmentVariable("Path", $NewUserPath, "User")
    }
    if (($env:Path.Split(";")) -notcontains $BinDir) {
        $env:Path = "$BinDir;$env:Path"
    }

    Write-Host "[JXE GLORY] Installed successfully! Command registered: JXEGLORY" -ForegroundColor Green

    if ($env:JXE_NO_AUTOSTART -eq "1") {
        Write-Host "[JXE GLORY] Run 'JXEGLORY' to start." -ForegroundColor Cyan
        exit 0
    }

    Write-Host "[JXE GLORY] Starting JXE GLORY..." -ForegroundColor Cyan
    & $ExePath
} finally {
    Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue
}
