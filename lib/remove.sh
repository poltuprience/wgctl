#!/bin/bash

##################################################
# wgctl - Remove Client
##################################################

SCRIPT="$(readlink -f "$0")"
BASE_DIR="$(cd "$(dirname "$SCRIPT")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/client.sh"
source "$BASE_DIR/lib/wireguard.sh"

##################################################
# Prerequisites
##################################################

require_root

##################################################
# Arguments
##################################################

CLIENT_NAME="$1"

[[ -n "$CLIENT_NAME" ]] || \
    error "Usage: wgctl remove <client>"

##################################################
# Validation
##################################################

validate_client_name "$CLIENT_NAME"

client_exists "$CLIENT_NAME" || \
    error "Client '$CLIENT_NAME' not found."

client_load "$CLIENT_NAME"

##################################################
# Client Information
##################################################

echo
echo "========================================"
echo " Client Information"
echo "========================================"
echo
echo "Client Name : $CLIENT_NAME"
echo "VPN IP      : $IP"
echo "Type        : $TYPE"
echo "Status      : $STATUS"
echo "Created     : $CREATED"
echo

##################################################
# Confirmation
##################################################

read -rp "Delete this client? (y/N): " CONFIRM

case "$CONFIRM" in
    y|Y)
        ;;
    *)
        echo
        info "Operation cancelled."
        exit 0
        ;;
esac

##################################################
# TODO
##################################################

##################################################
# Delete Client
##################################################

info "Removing client..."

client_delete "$CLIENT_NAME"

##################################################
# Remove Exported Configuration
##################################################

CLIENT_EXPORT="$CLIENT_EXPORT_DIR/$CLIENT_NAME.conf"

if [[ -f "$CLIENT_EXPORT" ]]; then

    info "Removing exported configuration..."

    rm -f "$CLIENT_EXPORT"

fi

##################################################
# Rebuild WireGuard
##################################################

wg_build_config

info "Restarting WireGuard..."

wg_restart

##################################################
# Verification
##################################################

client_exists "$CLIENT_NAME" && \
    error "Client still exists."

##################################################
# Finished
##################################################

echo
echo "========================================"
echo " Client Removed Successfully"
echo "========================================"
echo
echo "Client : $CLIENT_NAME"
echo

success "Client '$CLIENT_NAME' removed."

exit 0
