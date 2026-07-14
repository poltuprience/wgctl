#!/bin/bash

##################################################
# wgctl - Remove Client
##################################################

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/database.sh"
source "$BASE_DIR/lib/wireguard.sh"

##################################################
# Prerequisites
##################################################

require_root

##################################################
# Arguments
##################################################

NAME="$1"

[[ -n "$NAME" ]] || error "Usage: wgctl remove <client>"

##################################################
# Validation
##################################################

validate_client_name "$NAME"

CLIENT_PATH="$CLIENTDIR/$NAME"
CLIENT_DATABASE="$DBDIR/$NAME.db"
CLIENT_EXPORT="$CLIENT_EXPORT_DIR/$NAME.conf"

[[ -d "$CLIENT_PATH" ]] || \
    error "Client '$NAME' not found."

[[ -f "$CLIENT_DATABASE" ]] || \
    error "Database not found for '$NAME'."

##################################################
# Read Database
##################################################

source "$CLIENT_DATABASE"

echo
echo "========================================"
echo " Client Information"
echo "========================================"
echo
echo "Client Name : $NAME"
echo "VPN IP      : $IP"
echo "Type        : $TYPE"
echo "Status      : $STATUS"
echo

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
# Stop WireGuard
##################################################

info "Stopping WireGuard..."

if wg_interface_exists; then

    wg_stop

fi

##################################################
# Remove Peer
##################################################

info "Removing peer from WireGuard..."

wg_remove_peer "$NAME"

##################################################
# Remove Client Files
##################################################

info "Removing client files..."

rm -rf "$CLIENT_PATH"

##################################################
# Remove Exported Configuration
##################################################

if [[ -f "$CLIENT_EXPORT" ]]; then

    info "Removing exported configuration..."

    rm -f "$CLIENT_EXPORT"

fi

##################################################
# Remove Database
##################################################

info "Removing client database..."

db_delete "$NAME"

##################################################
# Reload WireGuard
##################################################

info "Reloading WireGuard..."

wg_reload

##################################################
# Verification
##################################################

if [[ -d "$CLIENT_PATH" ]]; then
    error "Client directory still exists."
fi

if [[ -f "$CLIENT_DATABASE" ]]; then
    error "Database still exists."
fi

##################################################
# Finished
##################################################

echo
echo "========================================"
echo " Client Removed Successfully"
echo "========================================"
echo
echo "Client : $NAME"
echo

success "Client '$NAME' removed."

exit 0
