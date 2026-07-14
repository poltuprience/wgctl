#!/bin/bash

SCRIPT="$(readlink -f "$0")"
BASE_DIR="$(cd "$(dirname "$SCRIPT")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"

##################################################
# Firewall Backend Detection
##################################################

detect_firewall_backend() {

    if command -v csf >/dev/null 2>&1; then
        echo "csf"
        return
    fi

    if command -v iptables >/dev/null 2>&1; then
        echo "iptables"
        return
    fi

    echo "none"
}

##################################################
# Install Firewall
##################################################

install_firewall() {

    case "$(detect_firewall_backend)" in

        csf)

            info "Installing CSF firewall..."

            cat > /etc/csf/csfpost.sh <<EOF
#!/bin/bash

# ==================================================
# Managed by wgctl
# Do not edit manually.
# ==================================================

iptables -C FORWARD -i ${WG_INTERFACE} -j ACCEPT 2>/dev/null || \
iptables -A FORWARD -i ${WG_INTERFACE} -j ACCEPT

iptables -C FORWARD -o ${WG_INTERFACE} -m conntrack --ctstate RELATED,ESTABLISHED 2>/dev/null || \
iptables -A FORWARD -o ${WG_INTERFACE} -m conntrack --ctstate RELATED,ESTABLISHED

iptables -t nat -C POSTROUTING -o ${SERVER_NIC} -j MASQUERADE 2>/dev/null || \
iptables -t nat -A POSTROUTING -o ${SERVER_NIC} -j MASQUERADE
EOF

            chmod +x /etc/csf/csfpost.sh

            info "Reloading CSF..."

            if csf -r >/dev/null 2>&1; then
                success "CSF firewall installed successfully."
            else
                error "Failed to reload CSF. Please run: sudo csf -r"
            fi

            ;;

        iptables)

            info "Applying iptables rules..."

            iptables -C FORWARD -i "${WG_INTERFACE}" -j ACCEPT 2>/dev/null || \
            iptables -A FORWARD -i "${WG_INTERFACE}" -j ACCEPT

            iptables -C FORWARD -o "${WG_INTERFACE}" -m conntrack --ctstate RELATED,ESTABLISHED 2>/dev/null || \
            iptables -A FORWARD -o "${WG_INTERFACE}" -m conntrack --ctstate RELATED,ESTABLISHED

            iptables -t nat -C POSTROUTING -o "${SERVER_NIC}" -j MASQUERADE 2>/dev/null || \
            iptables -t nat -A POSTROUTING -o "${SERVER_NIC}" -j MASQUERADE

            success "iptables firewall installed successfully."

            ;;

        *)

            error "No supported firewall backend found."

            ;;

    esac
}

##################################################
# Verify Firewall
##################################################

verify_firewall() {

    info "Not implemented yet."

}

##################################################
# Remove Firewall
##################################################

remove_firewall() {

    info "Not implemented yet."

}

##################################################
# Main
##################################################

CMD="${1:-}"

case "$CMD" in

    install)
        install_firewall
        ;;

    verify)
        verify_firewall
        ;;

    remove)
        remove_firewall
        ;;

    *)
        echo "Usage:"
        echo "  wgctl firewall install"
        echo "  wgctl firewall verify"
        echo "  wgctl firewall remove"
        ;;
esac
