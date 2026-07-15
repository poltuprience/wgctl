#!/bin/bash

##################################################
# wgctl - Show QR Code
##################################################

SCRIPT="$(readlink -f "$0")"
BASE_DIR="$(cd "$(dirname "$SCRIPT")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/client.sh"

##################################################
# Prerequisites
##################################################

require_root

##################################################
# Arguments
##################################################

CLIENT_NAME="$1"

[[ -n "$CLIENT_NAME" ]] || \
    error "Usage: wgctl qr <client>"

##################################################
# Validation
##################################################

validate_client_name "$CLIENT_NAME"

client_exists "$CLIENT_NAME" || \
    error "Client '$CLIENT_NAME' not found."

##################################################
# Configuration
##################################################

CLIENT_CONF="$(client_path "$CLIENT_NAME")/$CLIENT_NAME.conf"

[[ -f "$CLIENT_CONF" ]] || \
    error "Client configuration not found."

##################################################
# Display QR Code
##################################################

echo
info "Generating QR Code..."
echo

qrencode -t ansiutf8 < "$CLIENT_CONF"

echo
