#!/usr/bin/env bash

# chameleon uninstaller script
# Works on macOS, Linux, and Windows (Git Bash / MSYS2 / Cygwin)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source common utilities
source "$SCRIPT_DIR/lib/common.sh"

INSTALL_DIR="$CHAM_INSTALL_DIR"

echo -e "${BOLD}${CYAN}"
cat << 'EOF'
   ____/ /_  ____ _____ ___  ___  / /___  ____  ____
  / __/ __ \/ __ `/ __ `__ \/ _ \/ // _ \/ __ \/ __ \
 / /_/ / / / /_/ / / / / / /  __/ //  __/ /_/ / / / /
 \__/_/ /_/\__,_/_/ /_/ /_/\___/_/ \___/\____/_/ /_/
EOF
echo -e "${NC}"
echo -e "${BOLD}chameleon${NC} - Uninstaller ${YELLOW}(We'll miss you!)${NC}"
echo ""

# Find chameleon installation
find_chameleon() {
    if [[ -f "$INSTALL_DIR/chameleon" ]]; then
        CHAM_PATH="$INSTALL_DIR/chameleon"
        print_info "Found chameleon at: $CHAM_PATH"
        return 0
    fi

    if command -v chameleon &> /dev/null; then
        CHAM_PATH=$(which chameleon)
        print_info "Found chameleon at: $CHAM_PATH"
        return 0
    fi

    print_error "chameleon is not installed"
    exit 1
}

# Run a command with sudo on macOS/Linux, or directly on Windows (no sudo there).
# Removing from a user-owned dir (e.g. ~/bin) also doesn't need sudo.
# $1 is the directory the removal targets (defaults to INSTALL_DIR).
maybe_sudo() {
    local dir="${MAYBE_SUDO_DIR:-$INSTALL_DIR}"
    if is_windows || [[ -w "$dir" ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

# Remove chameleon binary and alias
remove_binary() {
    print_info "Removing chameleon binary and alias..."

    # Remove from the directory where chameleon was actually found, not the
    # assumed INSTALL_DIR — they differ when chameleon was installed to a
    # custom dir and CHAM_INSTALL_DIR isn't set at uninstall time.
    local install_dir
    install_dir="$(dirname "$CHAM_PATH")"

    MAYBE_SUDO_DIR="$install_dir" maybe_sudo rm -f "$CHAM_PATH"
    MAYBE_SUDO_DIR="$install_dir" maybe_sudo rm -f "$install_dir/cham"
    print_success "Removed chameleon and cham alias"
}

# Remove chameleon data
remove_data() {
    if [[ -d "$CHAM_DIR" ]]; then
        echo ""
        print_warning "Found chameleon data directory: $CHAM_DIR"

        # Count profiles
        local profile_count=0
        if [[ -d "$CHAM_STORE" ]]; then
            profile_count=$(find "$CHAM_STORE" -type f ! -name ".current" 2>/dev/null | wc -l | tr -d ' ')
        fi

        if [[ "$profile_count" -gt 0 ]]; then
            print_info "This directory contains $profile_count saved profile(s)"
        fi

        echo ""
        read -p "Do you want to remove all saved profiles and data? [y/N] " -n 1 -r
        echo

        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf "$CHAM_DIR"
            print_success "Removed $CHAM_DIR"
        else
            print_info "Kept data directory at $CHAM_DIR"
        fi
    fi
}

# Verify uninstallation
verify_uninstall() {
    echo ""

    if command -v chameleon &> /dev/null; then
        print_warning "chameleon is still available in PATH at: $(which chameleon)"
        print_info "You may need to restart your terminal"
    else
        print_success "chameleon has been completely removed"
    fi
}

# Show completion message
show_completion() {
    echo ""
    echo -e "${BOLD}Uninstallation complete!${NC}"
    echo ""
    echo -e "${CYAN}The chameleon has blended away... 🦎${NC}"
    echo ""
    echo "We hope chameleon served you well!"
    echo "If you have feedback or want to return someday:"
    echo ""
    echo -e "  ${YELLOW}⭐${NC} https://github.com/ayxsth/chameleon"
    echo ""
    echo -e "${GREEN}Goodbye, and happy coding!${NC}"
    echo ""
}

# Main uninstallation flow
main() {
    print_warning "This will uninstall chameleon from your system."
    echo ""
    echo "Are you sure you want the chameleon to disappear?"
    echo ""
    read -p "Continue with uninstallation? [y/N] " -n 1 -r
    echo

    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        print_success "Phew! The chameleon stays! 🦎"
        exit 0
    fi

    echo ""
    find_chameleon
    remove_binary
    remove_data
    verify_uninstall
    show_completion
}

main "$@"
