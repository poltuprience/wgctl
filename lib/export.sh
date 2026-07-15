#!/bin/bash

##################################################
# wgctl - Export Client Configuration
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
    error "Usage: wgctl export <client>"

##################################################
# Validation
##################################################

validate_client_name "$CLIENT_NAME"

client_exists "$CLIENT_NAME" || \
    error "Client '$CLIENT_NAME' not found."

##################################################
# Paths
##################################################

CLIENT_CONF="$(client_path "$CLIENT_NAME")/$CLIENT_NAME.conf"

[[ -f "$CLIENT_CONF" ]] || \
    error "Client configuration not found."

EXPORT_CONF="$CLIENT_EXPORT_DIR/$CLIENT_NAME.conf"

##################################################
# TODO
##################################################

##################################################
# Export Configuration
##################################################

info "Exporting client configuration..."

mkdir -p "$CLIENT_EXPORT_DIR"

cp "$CLIENT_CONF" "$EXPORT_CONF"

chmod 644 "$EXPORT_CONF"

success "Client configuration exported."

echo
echo "Export : $EXPORT_CONF"
echo

echo
info "Next step: export client configuration."
