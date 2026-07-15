#!/bin/bash

##################################################
# Build WireGuard Configuration
##################################################

wg_build_config() {

    local CLIENT_PATH
    local CLIENT_NAME
    local PUBLIC_KEY

    info "Building WireGuard configuration..."

    cat > "$WGCONF" <<EOF
[Interface]
Address = ${VPN_SERVER_IP}/${VPN_MASK}
ListenPort = ${SERVER_PORT}
PrivateKey = $(cat "$KEYDIR/server.key")

EOF

    for CLIENT_PATH in "$CLIENTDIR"/*; do

        [[ -d "$CLIENT_PATH" ]] || continue

        CLIENT_NAME="$(basename "$CLIENT_PATH")"

        client_exists "$CLIENT_NAME" || continue

        client_load "$CLIENT_NAME"

        [[ "$STATUS" == "enabled" ]] || continue

        PUBLIC_KEY="$(cat "$CLIENT_PATH/public.key")"

cat >> "$WGCONF" <<EOF

##################################################
# Client: $CLIENT_NAME
##################################################

[Peer]
PublicKey = $PUBLIC_KEY
AllowedIPs = $IP/32

EOF

    done

    success "WireGuard configuration rebuilt."

}


##################################################
# Server Keys
##################################################

wg_server_public_key() {

    cat "$KEYDIR/server.pub"

}

##################################################
# Restart Interface
##################################################

wg_restart() {

    wg_stop
    wg_start

}


##################################################
# Generate Client Keys
##################################################

wg_generate_client_keys() {

    local NAME="$1"

    local CLIENT_PATH="$CLIENTDIR/$NAME"

    mkdir -p "$CLIENT_PATH"

    wg genkey | tee "$CLIENT_PATH/private.key" | \
        wg pubkey > "$CLIENT_PATH/public.key"

    chmod 600 "$CLIENT_PATH/private.key"

}

##################################################
# Client Keys
##################################################

wg_client_private_key() {

    cat "$CLIENTDIR/$1/private.key"

}

wg_client_public_key() {

    cat "$CLIENTDIR/$1/public.key"

}


##################################################
# Latest Handshake
##################################################

wg_latest_handshake() {

    local PUBLIC_KEY="$1"

    wg show "$WG_INTERFACE" latest-handshakes | \
        awk -v key="$PUBLIC_KEY" '$1==key {print $2}'

}

##################################################
# Online Status
##################################################

wg_is_online() {

    local PUBLIC_KEY="$1"

    local HANDSHAKE

    HANDSHAKE="$(wg_latest_handshake "$PUBLIC_KEY")"

    [[ -n "$HANDSHAKE" && "$HANDSHAKE" != "0" ]]

}

##################################################
# Verify Interface
##################################################

wg_interface_exists() {

    ip link show "$WG_INTERFACE" >/dev/null 2>&1

}

##################################################
# Verify Configuration
##################################################

wg_verify_config() {

    [[ -f "$WGCONF" ]] || \
        error "WireGuard configuration not found."

    grep -q "^\[Interface\]" "$WGCONF" || \
        error "Invalid WireGuard configuration."

}

##################################################
# Start Interface
##################################################

wg_start() {

    wg_interface_exists && return 0

    wg-quick up "$WG_INTERFACE"

}

##################################################
# Stop Interface
##################################################

wg_stop() {

    wg_interface_exists || return 0

    wg-quick down "$WG_INTERFACE"

}

##################################################
# Enable WireGuard
##################################################

wg_enable() {

    info "Enabling WireGuard..."

    systemctl enable "wg-quick@$WG_INTERFACE"

    systemctl restart "wg-quick@$WG_INTERFACE"

    success "WireGuard started."

}
