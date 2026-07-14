#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/common.sh"

if [ ! -f "$WGCONF" ]; then
    error "WireGuard server is not initialized."
    error "Missing: $WGCONF"
    exit 1
fi

require_root
check_wg
create_export_dir

NAME="$1"
IP="$2"
TYPE="$3"

# Interactive mode
if [ -z "$NAME" ]; then
    read -rp "Client Name            : " NAME

    while [ -z "$NAME" ]; do
        read -rp "Client Name            : " NAME
    done

    read -rp "VPN IP (Enter = Auto) : " IP

    read -rp "Client Type [unknown] : " TYPE

    [ -z "$TYPE" ] && TYPE="unknown"
fi

# Default type when supplied via command line
[ -z "$TYPE" ] && TYPE="unknown"

# Check duplicate client
if [ -f "$DBDIR/$NAME.db" ]; then
    error "Client '$NAME' already exists."
fi

# Auto IP allocation
if [ -z "$IP" ]; then
    for i in $(seq 2 254); do
        CANDIDATE="$VPN_SUBNET.$i"
        if ! grep -q "AllowedIPs = $CANDIDATE/32" "$WGCONF"; then
            IP="$CANDIDATE"
            break
        fi
    done
fi

# Check duplicate IP
grep -q "AllowedIPs = $IP/32" "$WGCONF" && \
    error "VPN IP $IP already exists."

info "Generating keys..."

wg genkey | tee "$KEYDIR/${NAME}_private.key" | \
wg pubkey > "$KEYDIR/${NAME}_public.key"

chmod 600 "$KEYDIR/${NAME}_private.key"

CLIENT_PRIVATE_KEY=$(cat "$KEYDIR/${NAME}_private.key")
CLIENT_PUBLIC_KEY=$(cat "$KEYDIR/${NAME}_public.key")
SERVER_PUBLIC_KEY=$(cat "$KEYDIR/server_public.key")

info "Creating client configuration..."

cat > "$CLIENTDIR/${NAME}.conf" <<EOF
[Interface]
PrivateKey = $CLIENT_PRIVATE_KEY
Address = $IP/32
DNS = $VPN_DNS

[Peer]
PublicKey = $SERVER_PUBLIC_KEY
Endpoint = $SERVER_ENDPOINT:$SERVER_PORT
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

info "Updating WireGuard..."

cat >> "$WGCONF" <<EOF

[Peer]
# $NAME
PublicKey = $CLIENT_PUBLIC_KEY
AllowedIPs = $IP/32
EOF

wg syncconf $SERVER_INTERFACE <(wg-quick strip $SERVER_INTERFACE)

mkdir -p "$DBDIR"

info "Creating client database..."

cat > "$DBDIR/${NAME}.db" <<EOF
NAME=$NAME
IP=$IP
TYPE=$TYPE
STATUS=enabled
CREATED=$(date +%F)
EOF

mkdir -p "$CLIENT_EXPORT_DIR"

cp "$CLIENTDIR/${NAME}.conf" \
   "$CLIENT_EXPORT_DIR/${NAME}.conf"

echo
success "Client created"
echo "Client : $NAME"
echo "VPN IP : $IP"
echo "Config : $CLIENT_EXPORT_DIR/${NAME}.conf"
echo

qrencode -t ansiutf8 < "$CLIENTDIR/${NAME}.conf"
