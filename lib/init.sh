#!/bin/bash

##################################################
# wgctl - WireGuard Initialization
# Version : 0.2.0
##################################################

SCRIPT="$(readlink -f "$0")"
BASE_DIR="$(cd "$(dirname "$SCRIPT")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"

##################################################
# Check prerequisites
##################################################

check_prerequisites() {

    info "Checking prerequisites..."

    check_wireguard

    success "WireGuard is installed."

}

##################################################
# Configure WireGuard
##################################################

configure_wireguard() {

    info "Configuring WireGuard..."

    echo

    read -rp "Server Endpoint (Public IP or Domain): " SERVER_ENDPOINT

    [[ -n "$SERVER_ENDPOINT" ]] || \
        error "Server endpoint is required."

    read -rp "Server Port [51820]: " SERVER_PORT

    SERVER_PORT="${SERVER_PORT:-51820}"

    echo

}

##################################################
# Create directory structure
##################################################

create_directories() {

    info "Creating directory structure..."

    mkdir -p "$KEYDIR"
    mkdir -p "$CLIENTDIR"
    mkdir -p "$CLIENT_EXPORT_DIR"

    for dir in \
        "$KEYDIR" \
        "$CLIENTDIR" \
        "$CLIENT_EXPORT_DIR"
    do
        [[ -d "$dir" ]] || \
            error "Failed to create directory: $dir"
    done

    success "Directory structure ready."

}

##################################################
# Generate server key pair
##################################################

generate_server_keys() {

    info "Checking server keys..."

    local private_key="$KEYDIR/server.key"
    local public_key="$KEYDIR/server.pub"

    if [[ ! -f "$private_key" ]]; then

        info "Generating server private key..."

        wg genkey | tee "$private_key" | wg pubkey > "$public_key"

        chmod 600 "$private_key"
        chmod 644 "$public_key"

        success "Server key pair generated."

    else

        success "Server key pair already exists."

    fi

    [[ -f "$private_key" ]] || error "Missing server private key."
    [[ -f "$public_key" ]] || error "Missing server public key."

}

##################################################
# Create WireGuard configuration
##################################################

create_wg_config() {

    info "Checking WireGuard configuration..."

    local private_key="$KEYDIR/server.key"

    if [[ ! -f "$WGCONF" ]]; then

        info "Creating $WGCONF..."

        cat > "$WGCONF" <<EOF
[Interface]
Address = ${VPN_SERVER_IP}/${VPN_MASK}
ListenPort = ${SERVER_PORT}
PrivateKey = $(<"$private_key")
SaveConfig = true
EOF

        chmod 600 "$WGCONF"

        success "wg0.conf created."

    else

        success "wg0.conf already exists."

    fi

    [[ -f "$WGCONF" ]] || error "Failed to create $WGCONF."

}

##################################################
# Enable IPv4 Forwarding
##################################################

enable_ip_forwarding() {

    info "Checking IPv4 forwarding..."

    local sysctl_file="/etc/sysctl.d/99-wgctl.conf"

    if [[ ! -f "$sysctl_file" ]]; then

        cat > "$sysctl_file" <<EOF
net.ipv4.ip_forward=1
EOF

        success "Created $(basename "$sysctl_file")."

    else

        success "$(basename "$sysctl_file") already exists."

    fi

    sysctl --system >/dev/null

    if [[ "$(sysctl -n net.ipv4.ip_forward)" != "1" ]]; then
        error "Failed to enable IPv4 forwarding."
    fi

    success "IPv4 forwarding enabled."

}

##################################################
# Display initialization summary
##################################################

show_summary() {

    echo
    echo "========================================"
    echo " WireGuard Initialization Complete"
    echo "========================================"
    echo
    echo "Interface : $WG_INTERFACE"
    echo "Endpoint  : $SERVER_ENDPOINT:$SERVER_PORT"
    echo "VPN IP    : ${VPN_SERVER_IP}/${VPN_MASK}"
    echo "Config    : $WGCONF"
    echo
}

##################################################
# Main
##################################################

main() {

    echo
    echo "========================================"
    echo " wgctl Initialization"
    echo "========================================"
    echo

    require_root

    configure_wireguard

    check_prerequisites

    create_directories

    generate_server_keys

    create_wg_config

    enable_ip_forwarding
    
    "$BASE_DIR/lib/firewall.sh" install

    "$BASE_DIR/lib/firewall.sh" install

    info "Enabling WireGuard..."

    systemctl enable "wg-quick@$WG_INTERFACE" >/dev/null \
          || error "Failed to enable WireGuard."

    systemctl restart "wg-quick@$WG_INTERFACE" \
          || error "Failed to start WireGuard."

    success "WireGuard started."

    show_summary

}

##################################################
# Program Entry
##################################################

main "$@"
