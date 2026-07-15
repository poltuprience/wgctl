#!/bin/bash

##################################################
# wgctl - List Clients
##################################################

SCRIPT="$(readlink -f "$0")"
BASE_DIR="$(cd "$(dirname "$SCRIPT")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/client.sh"
source "$BASE_DIR/lib/wireguard.sh"

##################################################
# Prerequisites
##################################################

require_root

##################################################
# Header
##################################################

echo
printf "%0.s=" {1..95}
echo
printf "%-15s %-15s %-10s %-10s %-10s %-19s\n" "CLIENT" "VPN IP" "TYPE" "STATUS" "ONLINE" "CREATED"
printf "%0.s=" {1..95}
echo

##################################################
# Clients
##################################################

COUNT=0

for CLIENT_PATH in $(client_list); do

    CLIENT_NAME="$(basename "$CLIENT_PATH")"

    client_load "$CLIENT_NAME"

    ((COUNT++))

    PUBLIC_KEY="$(wg_client_public_key "$CLIENT_NAME")"
 
    if wg_is_online "$PUBLIC_KEY"; then
     
    ONLINE="Yes"

else

    ONLINE="No"

fi

    printf "%-15s %-15s %-10s %-10s %-10s %-19s\n" \
        "$CLIENT_NAME" \
        "$IP" \
        "$TYPE" \
        "$STATUS"\
        "$ONLINE"\
        "$CREATED"
done

echo
echo "Total Clients : $COUNT"

echo
