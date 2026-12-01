#!/usr/bin/env bash
set -euo pipefail

REPO="Itz-Jahid-X/JXE-GLORY-RELEASES"
BASE_URL="https://github.com/${REPO}/releases/latest/download"

log_info()  { printf "\033[0;36m[JXE GLORY]\033[0m %s\n" "$1"; }
log_ok()    { printf "\033[0;32m[JXE GLORY]\033[0m %s\n" "$1"; }
log_warn()  { printf "\033[0;33m[JXE GLORY]\033[0m %s\n" "$1"; }
log_err()   { printf "\033[0;31m[JXE GLORY]\033[0m %s\n" "$1" >&2; }

detect_env() {
    OS_NAME="$(uname -s 2>/dev/null || echo unknown)"
    ARCH_RAW="$(uname -m 2>/dev/null || echo unknown)"
    OS_OPT="$(uname -o 2>/dev/null || echo unknown)"

    IS_TERMUX=0
    if [ -n "${TERMUX_VERSION:-}" ] || [ -d "/data/data/com.termux" ] || [[ "${PREFIX:-}" == *"com.termux"* ]] || [ "$OS_OPT" = "Android" ]; then
        IS_TERMUX=1
    fi

    case "$ARCH_RAW" in
        x86_64|amd64)
            ARCH="x64"
            ;;
        aarch64|arm64)
            ARCH="arm64"
            ;;
        *)
            log_err "Unsupported CPU architecture: $ARCH_RAW (supported: x86_64, arm64/aarch64)"
            exit 1
            ;;
    esac

    if [ "$IS_TERMUX" -eq 1 ]; then
        if [ "$ARCH" != "arm64" ]; then
            log_err "Unsupported Termux architecture: $ARCH_RAW (requires ARM64)"
            exit 1
        fi
        PLATFORM="termux-arm64"
        ASSET="jxe-glory-termux-arm64.tar.gz"
    elif [ "$OS_NAME" = "Linux" ]; then
        PLATFORM="linux-${ARCH}"
        ASSET="jxe-glory-linux-${ARCH}.tar.gz"
    else
        log_err "Unsupported OS for install.sh: $OS_NAME. On Windows use install.ps1."
        exit 1
    fi
}

install_deps() {
    if [ "$IS_TERMUX" -eq 1 ]; then
        log_info "Detected Android Termux ARM64. Installing required packages..."
        pkg update -y
        pkg install -y python python-pip curl tar openssl libffi libcrypt ca-certificates
    else
        log_info "Detected ${PLATFORM}. Checking system dependencies..."
        if command -v apt-get >/dev/null 2>&1; then
            SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo"
            $SUDO apt-get update -qq
            $SUDO apt-get install -y -qq curl tar ca-certificates >/dev/null
        elif command -v dnf >/dev/null 2>&1; then
            SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo"
            $SUDO dnf install -y -q curl tar ca-certificates >/dev/null
        elif command -v pacman >/dev/null 2>&1; then
            SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo"
            $SUDO pacman -Sy --noconfirm --needed curl tar ca-certificates >/dev/null
        elif command -v apk >/dev/null 2>&1; then
            SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo"
            $SUDO apk add --no-cache curl tar ca-certificates libstdc++ >/dev/null
        fi
    fi
}

download_and_install() {
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT

    URL="${BASE_URL}/${ASSET}"
    log_info "Downloading ${ASSET} from ${REPO}..."
    if ! curl -fsSL "$URL" -o "${TMP_DIR}/${ASSET}"; then
        log_err "Failed to download ${URL}. Ensure a release has been published in ${REPO}."
        exit 1
    fi

    if curl -fsSL "${URL}.sha256" -o "${TMP_DIR}/${ASSET}.sha256" 2>/dev/null; then
        log_info "Verifying SHA256 checksum..."
        EXPECTED="$(awk '{print $1}' "${TMP_DIR}/${ASSET}.sha256")"
        if command -v sha256sum >/dev/null 2>&1; then
            ACTUAL="$(sha256sum "${TMP_DIR}/${ASSET}" | awk '{print $1}')"
            if [ -n "$EXPECTED" ] && [ "$EXPECTED" != "$ACTUAL" ]; then
                log_err "Checksum verification failed!"
                exit 1
            fi
        fi
    fi

    if [ "$IS_TERMUX" -eq 1 ]; then
        INSTALL_DIR="${JXE_INSTALL_DIR:-${PREFIX}/share/jxe-glory}"
        BIN_DIR="${JXE_BIN_DIR:-${PREFIX}/bin}"
        rm -rf "$INSTALL_DIR"
        mkdir -p "$INSTALL_DIR" "$BIN_DIR"
        tar -xzf "${TMP_DIR}/${ASSET}" -C "$TMP_DIR"
        cp -R "${TMP_DIR}/jxe-glory-termux-arm64/." "$INSTALL_DIR/"
        chmod +x "${INSTALL_DIR}/JXEGLORY"
        [ -f "${INSTALL_DIR}/JXEGLORY.bin" ] && chmod +x "${INSTALL_DIR}/JXEGLORY.bin"
        if [ -d "${INSTALL_DIR}/wheels" ] && [ -f "${INSTALL_DIR}/requirements.txt" ]; then
            log_info "Installing prebuilt Termux runtime dependencies..."
            pip install --no-cache-dir --no-index --find-links="${INSTALL_DIR}/wheels" -r "${INSTALL_DIR}/requirements.txt"
        elif [ -f "${INSTALL_DIR}/requirements.txt" ]; then
            log_info "Installing Python runtime dependencies for Termux..."
            pip install --no-cache-dir -r "${INSTALL_DIR}/requirements.txt"
        fi
        ln -sf "${INSTALL_DIR}/JXEGLORY" "${BIN_DIR}/JXEGLORY"
    else
        if [ -n "${JXE_INSTALL_DIR:-}" ]; then
            INSTALL_DIR="$JXE_INSTALL_DIR"
            BIN_DIR="${JXE_BIN_DIR:-$JXE_INSTALL_DIR}"
        elif [ "$(id -u)" -eq 0 ]; then
            INSTALL_DIR="/opt/jxe-glory"
            BIN_DIR="/usr/local/bin"
        else
            INSTALL_DIR="${HOME}/.local/share/jxe-glory"
            BIN_DIR="${HOME}/.local/bin"
        fi
        mkdir -p "$INSTALL_DIR" "$BIN_DIR"
        tar -xzf "${TMP_DIR}/${ASSET}" -C "$INSTALL_DIR"
        chmod +x "${INSTALL_DIR}/JXEGLORY"
        if [ "${INSTALL_DIR}/JXEGLORY" != "${BIN_DIR}/JXEGLORY" ]; then
            ln -sf "${INSTALL_DIR}/JXEGLORY" "${BIN_DIR}/JXEGLORY"
        fi
        if [[ ":$PATH:" != *":${BIN_DIR}:"* ]]; then
            for rc in "${HOME}/.bashrc" "${HOME}/.zshrc" "${HOME}/.profile"; do
                if [ -f "$rc" ] && ! grep -q "$BIN_DIR" "$rc" 2>/dev/null; then
                    printf '\nexport PATH="%s:$PATH"\n' "$BIN_DIR" >> "$rc"
                fi
            done
            export PATH="${BIN_DIR}:${PATH}"
        fi
    fi

    log_ok "JXE GLORY installed successfully (${PLATFORM})."
    log_ok "Command registered: JXEGLORY"
}

main() {
    detect_env
    install_deps
    download_and_install

    if [ "${JXE_NO_AUTOSTART:-0}" = "1" ]; then
        log_info "Skipping auto-start (JXE_NO_AUTOSTART=1). Run 'JXEGLORY' to start."
        exit 0
    fi

    log_info "Starting JXE GLORY..."
    if command -v JXEGLORY >/dev/null 2>&1; then
        exec JXEGLORY
    else
        exec "${BIN_DIR}/JXEGLORY"
    fi
}

main "$@"
