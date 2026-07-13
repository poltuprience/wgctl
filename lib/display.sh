#!/bin/bash

# Colors
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
CYAN="\033[36m"
RESET="\033[0m"

banner() {

echo
echo "=============================================================="
echo "                     WGCTL $(cat "$BASE_DIR/VERSION")"
echo "             WireGuard Management Utility"
echo "=============================================================="
echo

}

info() {
    echo -e "${BLUE}[*]${RESET} $1"
}

success() {
    echo -e "${GREEN}[✓]${RESET} $1"
}

warning() {
    echo -e "${YELLOW}[!]${RESET} $1"
}

error() {
    echo -e "${RED}[✗]${RESET} $1"
    exit 1
}

table_header() {

printf "\n"
printf "%-20s %-15s %-12s %-10s\n" \
"CLIENT" "VPN IP" "TYPE" "STATUS"

printf "%-20s %-15s %-12s %-10s\n" \
"--------------------" \
"---------------" \
"------------" \
"----------"

}

status_text() {

    case "$1" in
        online)
            echo "🟢 Online"
            ;;
        offline)
            echo "🟡 Offline"
            ;;
        disabled)
            echo "🔴 Disabled"
            ;;
        *)
            echo "Unknown"
            ;;
    esac

}
