#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/display.sh"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/database.sh"

require_root

table_header

for DB in $(db_list)
do
    unset NAME IP TYPE STATUS CREATED

    source "$DB"

    printf "%-20s %-15s %-12s %-10s\n" \
        "$NAME" "$IP" "$TYPE" "$STATUS"
done

echo
