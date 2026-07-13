#!/bin/bash

wg_reload() {
    wg syncconf "$SERVER_INTERFACE" <(wg-quick strip "$SERVER_INTERFACE")
}

wg_server_public_key() {
    cat "$KEYDIR/server_public.key"
}

wg_generate_keys() {

    local NAME="$1"

    wg genkey | tee "$KEYDIR/${NAME}_private.key" | \
        wg pubkey > "$KEYDIR/${NAME}_public.key"

    chmod 600 "$KEYDIR/${NAME}_private.key"
}

wg_client_private_key() {
    cat "$KEYDIR/${1}_private.key"
}

wg_client_public_key() {
    cat "$KEYDIR/${1}_public.key"
}

wg_add_peer() {

    local NAME="$1"
    local IP="$2"

cat >> "$WGCONF" <<EOF

[Peer]
# $NAME
PublicKey = $(wg_client_public_key "$NAME")
AllowedIPs = $IP/32
EOF

    wg_reload
}

wg_latest_handshake() {

    local PUBLIC_KEY="$1"

    wg show "$SERVER_INTERFACE" latest-handshakes | \
    awk -v key="$PUBLIC_KEY" '$1==key {print $2}'

}

wg_is_online() {

    local PUBLIC_KEY="$1"

    HANDSHAKE=$(wg_latest_handshake "$PUBLIC_KEY")

    [ "$HANDSHAKE" != "0" ] && [ -n "$HANDSHAKE" ]

}

wg_remove_peer() {

    local NAME="$1"

    awk -v name="$NAME" '
    BEGIN {
        remove=0
        block=""
    }

    /^\[Peer\]/ {
        if (block != "" && !remove)
            printf "%s", block

        block=$0 "\n"
        remove=0
        next
    }

    {
        block = block $0 "\n"

        if ($0 == "# " name)
            remove=1
    }

    END {
        if (block != "" && !remove)
            printf "%s", block
    }
    ' "$WGCONF" > "$WGCONF.tmp"

    mv "$WGCONF.tmp" "$WGCONF"

    wg_reload
}
