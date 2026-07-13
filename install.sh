#!/bin/bash

set -e

INSTALL_DIR="/opt/wgctl"
BIN_DIR="/usr/local/bin"

if [ "$EUID" -ne 0 ]; then
    echo "Please run as root."
    exit 1
fi

echo "Checking dependencies..."

for cmd in bash wg qrencode; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing dependency: $cmd"
        exit 1
    fi
done

echo "Creating directories..."

mkdir -p "$INSTALL_DIR"
mkdir -p /etc/wireguard/db

echo "Copying files..."

cp -r ./* "$INSTALL_DIR"

chmod +x "$INSTALL_DIR/wgctl"
chmod +x "$INSTALL_DIR"/lib/*.sh

echo "Installing launcher..."

ln -sf "$INSTALL_DIR/wgctl" "$BIN_DIR/wgctl"

echo
echo "Installation completed."
echo
echo "Run:"
echo "    wgctl"
