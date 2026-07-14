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

            info "Installing CSF integration..."

            if [[ ! -f /etc/csf/csfpost.sh ]]; then

                cat > /etc/csf/csfpost.sh <<'EOF'
#!/bin/bash

# Managed by wgctl

EOF

                chmod +x /etc/csf/csfpost.sh

                success "Created /etc/csf/csfpost.sh"

            else

                success "/etc/csf/csfpost.sh already exists."

            fi
            ;;

        iptables)

            info "Using direct iptables backend."

            ;;

        *)

            error "No supported firewall backend found."
            ;;

    esac
}

##################################################
# Main
##################################################

CMD="${1:-}"

case "$CMD" in

    install)
        install_firewall
        ;;

    apply)
        info "Not implemented yet."
        ;;

    verify)
        info "Not implemented yet."
        ;;

    remove)
        info "Not implemented yet."
        ;;

    *)
        echo "Usage:"
        echo "  wgctl firewall install"
        echo "  wgctl firewall apply"
        echo "  wgctl firewall verify"
        echo "  wgctl firewall remove"
        ;;
esac
