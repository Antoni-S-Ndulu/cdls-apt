#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://antoni-s-ndulu.github.io/cdls-apt"
LIST_FILE="/etc/apt/sources.list.d/cdls.list"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Please run as root (e.g., curl -fsSL $REPO_URL/install.sh | sudo bash)" >&2
    exit 1
fi

echo "Configuring cdls APT repository..."
echo "deb [trusted=yes] ${REPO_URL} stable main" > "$LIST_FILE"

echo "Updating package lists..."
apt-get update -qq

echo "Installing cdls..."
DEBIAN_FRONTEND=noninteractive apt-get install -y cdls

TARGET_USER="${SUDO_USER:-root}"
USER_SHELL=$(getent passwd "$TARGET_USER" | cut -d: -f7)
USER_SHELL="${USER_SHELL:-/bin/bash}"

echo "cdls installed and configured! Reloading shell..."

# Automatically reload user's interactive shell (~/.zshrc or ~/.bashrc) if a TTY is attached
if [[ -e /dev/tty ]]; then
    if [[ "$TARGET_USER" != "root" ]]; then
        exec sudo -u "$TARGET_USER" "$USER_SHELL" -i </dev/tty >/dev/tty 2>&1
    else
        exec "$USER_SHELL" -i </dev/tty >/dev/tty 2>&1
    fi
fi
