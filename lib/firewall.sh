#!/bin/bash

##################################################
# wgctl - Firewall Management
##################################################

SCRIPT="$(readlink -f "$0")"
BASE_DIR="$(cd "$(dirname "$SCRIPT")/.." && pwd)"

source "$BASE_DIR/config"
source "$BASE_DIR/lib/common.sh"
source "$BASE_DIR/lib/display.sh"

##################################################
# Prerequisites
##################################################

require_root

##################################################
# Detect Firewall
##################################################

detect_firewall() {

    if command -v csf >/dev/null 2>&1; then
        FIREWALL="csf"
    else
        FIREWALL="unknown"
    fi

}

##################################################
# CSF Install
##################################################

csf_install() {

    info "Installing CSF firewall..."

    local CSFPOST="/etc/csf/csfpost.sh"

    if [[ -f "$CSFPOST" ]]; then

        info "Updating WGCTL firewall rules..."

        sed -i '/# BEGIN WGCTL/,/# END WGCTL/d' "$CSFPOST"
sed -i '/^source \/opt\/wgctl\/config$/d' "$CSFPOST"

sed -i '1a\
source /opt/wgctl/config
' "$CSFPOST"

    else

        info "Creating csfpost.sh..."

        cat > "$CSFPOST" <<EOF
#!/bin/bash

source /opt/wgctl/config

EOF

    fi

    cat >> "$CSFPOST" <<'EOF'

##################################################
# BEGIN WGCTL
##################################################

iptables -C FORWARD -i "$WG_INTERFACE" -j ACCEPT 2>/dev/null || \
iptables -A FORWARD -i "$WG_INTERFACE" -j ACCEPT

iptables -C FORWARD -o "$WG_INTERFACE" \
    -m conntrack --ctstate RELATED,ESTABLISHED \
    -j ACCEPT 2>/dev/null || \
iptables -A FORWARD -o "$WG_INTERFACE" \
    -m conntrack --ctstate RELATED,ESTABLISHED \
    -j ACCEPT

iptables -t nat -C POSTROUTING -o "$SERVER_NIC" -j MASQUERADE 2>/dev/null || \
iptables -t nat -A POSTROUTING -o "$SERVER_NIC" -j MASQUERADE

##################################################
# END WGCTL
##################################################

EOF

    chmod +x "$CSFPOST"

    info "Reloading CSF..."

    csf -r >/dev/null

    success "CSF firewall installed successfully."

}

##################################################
# CSF Verify
##################################################

csf_verify() {

    info "CSF verification not implemented yet."

}

##################################################
# CSF Remove
##################################################

csf_remove() {

    info "CSF remove not implemented yet."

}

##################################################
# Install
##################################################

firewall_install() {

    detect_firewall

    case "$FIREWALL" in

        csf)
            csf_install
            ;;

        *)
            error "CSF firewall not found."
            ;;

    esac

}

##################################################
# Verify
##################################################

firewall_verify() {

    detect_firewall

    case "$FIREWALL" in

        csf)
            csf_verify
            ;;

        *)
            error "CSF firewall not found."
            ;;

    esac

}

##################################################
# Remove
##################################################

firewall_remove() {

    detect_firewall

    case "$FIREWALL" in

        csf)
            csf_remove
            ;;

        *)
            error "CSF firewall not found."
            ;;

    esac

}

##################################################
# Main
##################################################

case "$1" in

    install)
        firewall_install
        ;;

    verify)
        firewall_verify
        ;;

    remove)
        firewall_remove
        ;;

    *)
        echo "Usage:"
        echo "  wgctl firewall install"
        echo "  wgctl firewall verify"
        echo "  wgctl firewall remove"
        exit 1
        ;;

esac
