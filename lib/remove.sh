#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/database.sh"
source "$BASE_DIR/lib/wireguard.sh"

require_root

NAME="$1"

if [ -z "$NAME" ]; then
    error "Usage: wgctl remove <client>"
fi

if ! db_exists "$NAME"; then
    error "Client '$NAME' not found."
fi

echo "Client : $NAME"
read -rp "Delete this client? (y/N): " CONFIRM

case "$CONFIRM" in
    y|Y) ;;
    *) echo "Cancelled."; exit 0 ;;
esac

wg_remove_peer "$NAME"

rm -f "$KEYDIR/${NAME}_private.key"
rm -f "$KEYDIR/${NAME}_public.key"

rm -f "$CLIENTDIR/${NAME}.conf"
rm -f "$CLIENT_EXPORT_DIR/${NAME}.conf"

db_delete "$NAME"

wg_reload

success "Client '$NAME' removed."
