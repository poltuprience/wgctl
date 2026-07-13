#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/common.sh"

require_root

NAME="$1"

if [ -z "$NAME" ]; then
    error "Usage: wgctl qr <client>"
fi

if [ ! -f "$CLIENTDIR/$NAME.conf" ]; then
    error "Client '$NAME' not found."
fi

qrencode -t ansiutf8 < "$CLIENTDIR/$NAME.conf"
