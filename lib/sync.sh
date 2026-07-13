#!/bin/bash

wg_sync() {

    echo "Scanning WireGuard..."

}

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/database.sh"

echo "Scanning WireGuard..."
echo

WG_CLIENTS=$(awk '
/^# / {
    NAME = substr($0,3)
}

/^PublicKey = / {
    PUBKEY = $3
}

/^AllowedIPs = / {
    IP = $3
    print NAME "|" IP "|" PUBKEY
}
' "$WGCONF")

echo "$WG_CLIENTS"


echo

echo


echo "Checking database..."

for DB in $(db_list); do
    basename "$DB" .db
done
