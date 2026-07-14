#!/bin/bash

##################################################
# WireGuard Helpers
##################################################

##################################################
# Server Keys
##################################################

wg_server_public_key() {

    cat "$KEYDIR/server.pub"

}

##################################################
# Reload Interface
##################################################

wg_reload() {

    if ip link show "$WG_INTERFACE" >/dev/null 2>&1; then

        wg syncconf "$WG_INTERFACE" <(wg-quick strip "$WG_INTERFACE")

    else

        wg-quick up "$WG_INTERFACE"

    fi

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
# Add Peer
##################################################

wg_add_peer() {

    local NAME="$1"
    local IP="$2"

cat >> "$WGCONF" <<EOF

##################################################
# Client: $NAME
##################################################

[Peer]
PublicKey = $(wg_client_public_key "$NAME")
AllowedIPs = $IP/32

EOF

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
# Remove Peer
##################################################

wg_remove_peer() {

    local NAME="$1"
    local TMP="${WGCONF}.tmp"

    info "Removing peer '$NAME'..."

    local skip=0

    > "$TMP"

    while IFS= read -r line || [[ -n "$line" ]]; do

        ##################################################
        # Detect Client Block
        ##################################################

        if [[ "$line" =~ ^#\ Client:\ (.*)$ ]]; then

            CLIENT="${BASH_REMATCH[1]}"

            if [[ "$CLIENT" == "$NAME" ]]; then
                skip=1

                # Remove previous separator already written
                sed -i '$d' "$TMP"

                continue
            fi

        fi

        ##################################################
        # End of Peer Block
        ##################################################

        if [[ $skip -eq 1 ]]; then

            if [[ "$line" == "##################################################" ]]; then
                skip=0
            fi

            continue

        fi

        echo "$line" >> "$TMP"

    done < "$WGCONF"

    ##################################################
    # Verification
    ##################################################

    grep -q "^\[Interface\]" "$TMP" || {
        rm -f "$TMP"
        error "Generated configuration is invalid."
    }

    ##################################################
    # Replace Configuration
    ##################################################

    mv "$TMP" "$WGCONF"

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
