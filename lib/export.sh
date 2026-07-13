#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/common.sh"

require_root

NAME="$1"

if [ -z "$NAME" ]; then
    error "Usage: wgctl export <client>"
fi

mkdir -p "$CLIENT_EXPORT_DIR"

if [ ! -f "$CLIENTDIR/$NAME.conf" ]; then
    error "Client '$NAME' not found."
fi

cp "$CLIENTDIR/$NAME.conf" \
   "$CLIENT_EXPORT_DIR/$NAME.conf"

success "Exported to $CLIENT_EXPORT_DIR/$NAME.conf"
