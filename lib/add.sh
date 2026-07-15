#!/bin/bash

##################################################
# wgctl - Add Client
##################################################

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/client.sh"
source "$BASE_DIR/lib/wireguard.sh"

##################################################
# Prerequisites
##################################################

require_root
check_wireguard
check_qrencode

[[ -f "$WGCONF" ]] || \
    error "WireGuard is not initialized."

create_export_dir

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
# Client Variables
##################################################

CLIENT_NAME="$NAME"

CLIENT_DIR="$CLIENTDIR/$CLIENT_NAME"

WGCTL_CONF="$CLIENT_DIR/wgctl.conf"

CLIENT_CONF="$CLIENT_DIR/$CLIENT_NAME.conf"

PRIVATE_KEY="$CLIENT_DIR/private.key"

PUBLIC_KEY="$CLIENT_DIR/public.key"

##################################################
# Duplicate Client
##################################################

if client_exists "$CLIENT_NAME"; then
    error "Client '$CLIENT_NAME' already exists."
fi

##################################################
# Allocate VPN IP
##################################################

if [[ -z "$IP" ]]; then

    info "Searching for next available VPN IP..."

    IP="$(client_next_ip)"

    [[ -n "$IP" ]] || \
        error "No available VPN IP addresses."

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
# Check Duplicate IP
##################################################

if client_ip_exists "$IP"; then
    error "VPN IP already assigned: $IP"
fi

##################################################
# Create Client Directory
##################################################

info "Creating client directory..."

mkdir -p "$CLIENT_DIR"

success "Client directory created."

##################################################
# Generate Client Keys
##################################################

info "Generating client keys..."

wg_generate_client_keys "$CLIENT_NAME"

success "Client keys generated."

##################################################
# Read Keys
##################################################

CLIENT_PRIVATE="$(cat "$PRIVATE_KEY")"
CLIENT_PUBLIC="$(cat "$PUBLIC_KEY")"

SERVER_PUBLIC="$(wg_server_public_key)"

##################################################
# Create WireGuard Client Configuration
##################################################

info "Creating WireGuard client configuration..."

cat > "$CLIENT_CONF" <<EOF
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

chmod 600 "$CLIENT_CONF"

success "WireGuard client configuration created."

##################################################
# Create wgctl Configuration
##################################################

info "Creating wgctl configuration..."

CREATED="$(date '+%F %T')"
STATUS="enabled"

client_save "$CLIENT_NAME"

success "wgctl configuration created."

##################################################
# Export Client Configuration
##################################################

info "Exporting client configuration..."

cp "$CLIENT_CONF" "$CLIENT_EXPORT_DIR/$CLIENT_NAME.conf"

cp -p "$CLIENT_CONF" "$CLIENT_EXPORT_DIR/$CLIENT_NAME.conf"

success "Client configuration exported."

##################################################
# Build WireGuard Configuration
##################################################

wg_build_config

##################################################
# Restart WireGuard
##################################################

info "Restarting WireGuard..."

wg_restart

success "WireGuard restarted."

##################################################
# Verify Client Added
##################################################

if ! client_ip_exists "$IP"; then
    error "Client was not added to WireGuard configuration."
fi

success "Client added to WireGuard."

