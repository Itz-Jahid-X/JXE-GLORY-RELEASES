# JXE GLORY

Official distribution repository for **JXE GLORY** compiled builds and installers.

## Quick Install

### Linux (x86_64 / ARM64) & Android Termux (ARM64)

```bash
curl -fsSL https://raw.githubusercontent.com/Itz-Jahid-X/JXE-GLORY-RELEASES/main/install.sh | bash
```

### Windows (x64 PowerShell)

```powershell
irm https://raw.githubusercontent.com/Itz-Jahid-X/JXE-GLORY-RELEASES/main/install.ps1 | iex
```

## Launch

After installation, start the application from any terminal with:

```bash
JXEGLORY
```

Web interface defaults to `http://localhost:20000` (configurable via `PORT` or `--port`).

## Updating

Re-run the installation command for your platform to download and install the latest compiled release. Persistent user data (`~/.jxe-glory` or `$JXE_DATA_DIR`) is preserved across updates.

## Supported Platforms

- **Windows x64** (`jxe-glory-windows-x64.zip`)
- **Linux x86_64** (`jxe-glory-linux-x64.tar.gz`)
- **Linux ARM64** (`jxe-glory-linux-arm64.tar.gz`)
- **Android Termux ARM64** (`jxe-glory-termux-arm64.tar.gz`)
