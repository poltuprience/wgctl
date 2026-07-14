#!/bin/bash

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
# CSF
##################################################

get_csf_post_file() {

    if [[ -f /usr/local/include/csf/post.d/wgctl.sh ]]; then
        echo "/usr/local/include/csf/post.d/wgctl.sh"
        return
    fi

    if [[ -f /etc/csf/csfpost.sh ]]; then
        echo "/etc/csf/csfpost.sh"
        return
    fi

    echo ""
}

##################################################
# Configure Firewall
##################################################

configure_firewall() {

    case "$(detect_firewall_backend)" in

        csf)
            configure_csf
            ;;

        iptables)
            configure_iptables
            ;;

        *)
            error "No supported firewall backend found."
            ;;
    esac
}

##################################################
# CSF
##################################################

configure_csf() {

    info "Firewall backend: CSF"

    local post_file

    post_file="$(get_csf_post_file)"

    [[ -n "$post_file" ]] || error "Unable to locate csfpost.sh"

    info "Using: $post_file"

    success "CSF support detected."

}

##################################################
# iptables
##################################################

configure_iptables() {

    info "Firewall backend: iptables"

    success "iptables support detected."

}
