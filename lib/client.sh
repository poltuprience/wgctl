#!/bin/bash

##################################################
# Client Helpers
##################################################

##################################################
# Check VPN IP Exists
##################################################

client_ip_exists() {

    local SEARCH_IP="$1"
    local CLIENT
    local CLIENT_IP

    for CLIENT in "$CLIENTDIR"/*; do

        [[ -d "$CLIENT" ]] || continue
        [[ -f "$CLIENT/wgctl.conf" ]] || continue

        CLIENT_IP="$(
            awk -F'"' '/^IP=/{print $2}' "$CLIENT/wgctl.conf"
        )"

        [[ "$CLIENT_IP" == "$SEARCH_IP" ]] && return 0

    done

    return 1

}

##################################################
# Next Available VPN IP
##################################################

client_next_ip() {

    local CANDIDATE

    for i in $(seq 10 254); do

        CANDIDATE="$VPN_SUBNET.$i"

        if ! client_ip_exists "$CANDIDATE"; then
            echo "$CANDIDATE"
            return 0
        fi

    done

    return 1

}

##################################################
# Client Path
##################################################

client_path() {

    echo "$CLIENTDIR/$1"

}

##################################################
# Client Configuration
##################################################

client_config() {

    echo "$(client_path "$1")/wgctl.conf"

}

##################################################
# Client Exists
##################################################

client_exists() {

    [[ -d "$(client_path "$1")" ]]

}

##################################################
# Load Client
##################################################

client_load() {

    local NAME="$1"

    local FILE

    FILE="$(client_config "$NAME")"

    [[ -f "$FILE" ]] || \
        error "Client configuration not found."

    source "$FILE"

}

##################################################
# Save Client
##################################################

client_save() {

    local CLIENT_NAME="$1"

    local FILE

    FILE="$(client_config "$CLIENT_NAME")"

    cat > "$FILE" <<EOF
NAME="$CLIENT_NAME"
IP="$IP"
TYPE="$TYPE"
STATUS="$STATUS"
CREATED="$CREATED"
EOF

    chmod 600 "$FILE"

}

##################################################
# Delete Client
##################################################

client_delete() {

    rm -rf "$(client_path "$1")"

}

##################################################
# List Clients
##################################################

client_list() {

    find "$CLIENTDIR" \
        -mindepth 1 \
        -maxdepth 1 \
        -type d | sort

}
