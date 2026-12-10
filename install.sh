#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/Antoni-S-Ndulu/cdls-apt"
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

TARGET_USER="${SUDO_USER:-}"
if [[ -n "$TARGET_USER" && "$TARGET_USER" != "root" ]]; then
    USER_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
    echo "Installed! Run 'source ~/.bashrc' (or open a new terminal) and try: cdls --help"
    echo "Wrapper configured in: ${USER_HOME:-$HOME}/.bashrc"
else
    echo "Installed! Run 'source ~/.bashrc' (or open a new terminal) and try: cdls --help"
fi
