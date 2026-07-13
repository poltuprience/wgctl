#!/bin/bash

##################################################
# Version
##################################################

VERSION="$(cat "$(dirname "$0")/../VERSION" 2>/dev/null || echo "dev")"

##################################################
# Display Helpers
##################################################

error() {
    echo "ERROR: $*" >&2
    exit 1
}

info() {
    echo "INFO : $*"
}

success() {
    echo "OK   : $*"
}

##################################################
# Validation
##################################################

require_root() {
    [[ $EUID -eq 0 ]] || error "Run with sudo."
}

check_command() {
    command -v "$1" >/dev/null 2>&1 || error "Missing command: $1"
}

check_wireguard() {
    check_command wg
    check_command wg-quick
}

check_qrencode() {
    check_command qrencode
}

##################################################
# Directories
##################################################

create_export_dir() {
    mkdir -p "$CLIENT_EXPORT_DIR"
}
