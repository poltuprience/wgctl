#!/bin/bash

##################################################
# Version
##################################################

VERSION="$(cat "$(dirname "$0")/../VERSION" 2>/dev/null || echo "dev")"

##################################################
# Display Helpers
##################################################

info() {
    echo "INFO : $*"
}

success() {
    echo "OK   : $*"
}

error() {
    echo "ERROR: $*" >&2
    exit 1
}

##################################################
# Validation
##################################################

require_root() {

    [[ $EUID -eq 0 ]] || error "Run with sudo."

}

check_command() {

    command -v "$1" >/dev/null 2>&1 || \
        error "Missing command: $1"

}

check_wireguard() {

    check_command wg
    check_command wg-quick

}

check_qrencode() {

    check_command qrencode

}

##################################################
# Files
##################################################

file_exists() {

    [[ -f "$1" ]] || error "Missing file: $1"

}

directory_exists() {

    [[ -d "$1" ]] || error "Missing directory: $1"

}

##################################################
# Directories
##################################################

create_export_dir() {

    mkdir -p "$CLIENT_EXPORT_DIR"

}

##################################################
# Client Validation
##################################################

validate_client_name() {

    local name="$1"

    [[ -n "$name" ]] || error "Client name cannot be empty."

    [[ "$name" =~ ^[A-Za-z0-9_-]+$ ]] || \
        error "Invalid client name."

}
