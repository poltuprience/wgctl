#!/bin/bash

##################################################
# wgctl - Add Client
##################################################

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"

##################################################
# Prerequisites
##################################################

require_root
check_wireguard
check_qrencode
create_export_dir

if [[ ! -f "$WGCONF" ]]; then
    error "WireGuard is not initialized."
fi

##################################################
# Arguments
##################################################

NAME="$1"
IP="$2"
TYPE="$3"

##################################################
# Interactive Mode
##################################################

if [[ -z "$NAME" ]]; then

    echo

    read -rp "Client Name              : " NAME

    while [[ -z "$NAME" ]]; do
        read -rp "Client Name              : " NAME
    done

    read -rp "VPN IP (Auto = Enter)    : " IP

    read -rp "Client Type [unknown]    : " TYPE

fi

[[ -z "$TYPE" ]] && TYPE="unknown"

##################################################
# Validation
##################################################

validate_client_name "$NAME"

##################################################
# Client Paths
##################################################

CLIENT_PATH="$CLIENTDIR/$NAME"

CLIENT_PRIVATE_KEY="$CLIENT_PATH/private.key"
CLIENT_PUBLIC_KEY="$CLIENT_PATH/public.key"

CLIENT_CONFIG="$CLIENT_PATH/$NAME.conf"

CLIENT_DATABASE="$DBDIR/$NAME.db"

##################################################
# Duplicate Client
##################################################

if [[ -d "$CLIENT_PATH" ]]; then
    error "Client '$NAME' already exists."
fi

if [[ -f "$CLIENT_DATABASE" ]]; then
    error "Database already exists for '$NAME'."
fi

##################################################
# Create Directories
##################################################

mkdir -p "$CLIENT_PATH"
mkdir -p "$DBDIR"

##################################################
# IP Allocation
##################################################

if [[ -z "$IP" ]]; then

    info "Searching for next available VPN IP..."

    for i in $(seq 10 254); do

        CANDIDATE="$VPN_SUBNET.$i"

        if ! grep -q "AllowedIPs = ${CANDIDATE}/32" "$WGCONF"; then
            IP="$CANDIDATE"
            break
        fi

    done

    [[ -n "$IP" ]] || error "No available VPN IP addresses."

else

    if [[ "$IP" =~ ^[0-9]+$ ]]; then

        [[ "$IP" -ge 2 && "$IP" -le 254 ]] || \
            error "Invalid host number."

        IP="$VPN_SUBNET.$IP"

    elif [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then

        :

    else

        error "Invalid VPN IP."

    fi

fi

##################################################
# Duplicate IP
##################################################

grep -q "AllowedIPs = ${IP}/32" "$WGCONF" && \
    error "VPN IP already assigned: $IP"

##################################################
# Generate Keys
##################################################

info "Generating client keys..."

wg genkey | tee "$CLIENT_PRIVATE_KEY" | \
wg pubkey > "$CLIENT_PUBLIC_KEY"

chmod 600 "$CLIENT_PRIVATE_KEY"

CLIENT_PRIVATE=$(<"$CLIENT_PRIVATE_KEY")
CLIENT_PUBLIC=$(<"$CLIENT_PUBLIC_KEY")

SERVER_PUBLIC=$(<"$KEYDIR/server.pub")

##################################################
# Create Client Configuration
##################################################

info "Creating client configuration..."

cat > "$CLIENT_CONFIG" <<EOF
[Interface]
PrivateKey = $CLIENT_PRIVATE
Address = $IP/32
DNS = $VPN_DNS

[Peer]
PublicKey = $SERVER_PUBLIC
Endpoint = $SERVER_ENDPOINT:$SERVER_PORT
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

chmod 600 "$CLIENT_CONFIG"

##################################################
# Update WireGuard Configuration
##################################################

info "Adding peer to WireGuard..."

cat >> "$WGCONF" <<EOF

##################################################
# Client: $NAME
##################################################

[Peer]
PublicKey = $CLIENT_PUBLIC
AllowedIPs = $IP/32

EOF

##################################################
# Reload WireGuard
##################################################

info "Reloading WireGuard..."

if ! wg syncconf "$WG_INTERFACE" <(wg-quick strip "$WG_INTERFACE"); then

    error "Failed to reload WireGuard."

fi

success "WireGuard updated successfully."

##################################################
# Create Client Database
##################################################

info "Creating client database..."

cat > "$CLIENT_DATABASE" <<EOF
NAME=$NAME
IP=$IP
TYPE=$TYPE
STATUS=enabled
CREATED="$(date '+%F %T')"
EOF

success "Client database created."

##################################################
# Export Configuration
##################################################

info "Exporting client configuration..."

mkdir -p "$CLIENT_EXPORT_DIR"

cp "$CLIENT_CONFIG" \
   "$CLIENT_EXPORT_DIR/$NAME.conf"

success "Configuration exported."

##################################################
# Summary
##################################################

echo
echo "========================================"
echo " Client Created Successfully"
echo "========================================"
echo
echo "Client Name : $NAME"
echo "VPN IP      : $IP"
echo "Type        : $TYPE"
echo "Config File : $CLIENT_EXPORT_DIR/$NAME.conf"
echo

##################################################
# Display QR Code
##################################################

info "Generating QR code..."

qrencode -t ansiutf8 < "$CLIENT_CONFIG"

echo

success "Client '$NAME' is ready."

echo

##################################################
# Final Validation
##################################################

if [[ ! -f "$CLIENT_CONFIG" ]]; then
    error "Client configuration was not created."
fi

if [[ ! -f "$CLIENT_PRIVATE_KEY" ]]; then
    error "Client private key missing."
fi

if [[ ! -f "$CLIENT_PUBLIC_KEY" ]]; then
    error "Client public key missing."
fi

##################################################
# Verify Peer
##################################################

if ! grep -q "AllowedIPs = ${IP}/32" "$WGCONF"; then
    error "Peer verification failed."
fi

##################################################
# Finished
##################################################

success "Operation completed successfully."

exit 0
