#!/usr/bin/env bash

# chameleon installer script
# Works on macOS, Linux, and Windows (Git Bash / MSYS2 / Cygwin)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source common utilities
source "$SCRIPT_DIR/lib/common.sh"

INSTALL_DIR="$CHAM_INSTALL_DIR"

echo -e "${BOLD}${CYAN}"
cat << 'EOF'
        __                         __
   ____/ /_  ____ _____ ___  ___  / /___  ____  ____
  / __/ __ \/ __ `/ __ `__ \/ _ \/ // _ \/ __ \/ __ \
 / /_/ / / / /_/ / / / / / /  __/ //  __/ /_/ / / / /
 \__/_/ /_/\__,_/_/ /_/ /_/\___/_/ \___/\____/_/ /_/
EOF
echo -e "${NC}"
echo -e "${BOLD}chameleon${NC} (cham) - adapts environments 🦎"
echo ""

# Check if chameleon is already installed
check_existing() {
    if command -v chameleon &> /dev/null; then
        local existing_path
        existing_path=$(which chameleon)
        print_warning "chameleon is already installed at: $existing_path"
        read -p "Do you want to overwrite it? [y/N] " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Installation cancelled"
            exit 0
        fi
    fi
}

# Run a command with sudo on macOS/Linux, or directly on Windows (no sudo there).
# Installing into a user-owned dir (e.g. ~/bin) also doesn't need sudo.
maybe_sudo() {
    if is_windows || [[ -w "$INSTALL_DIR" ]] || [[ ! -e "$INSTALL_DIR" && -w "$(dirname "$INSTALL_DIR")" ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

# Install chameleon
install_chameleon() {
    print_info "Installing chameleon to $INSTALL_DIR..."

    # Check if source file exists
    if [[ ! -f "$SCRIPT_DIR/bin/chameleon" ]]; then
        print_error "Source file not found: $SCRIPT_DIR/bin/chameleon"
        exit 1
    fi

    # Create install directory if it doesn't exist
    if [[ ! -d "$INSTALL_DIR" ]]; then
        maybe_sudo mkdir -p "$INSTALL_DIR"
    fi

    # Copy the script
    maybe_sudo cp "$SCRIPT_DIR/bin/chameleon" "$INSTALL_DIR/chameleon"
    maybe_sudo chmod +x "$INSTALL_DIR/chameleon"

    # Create the 'cham' alias. Symlinks usually require admin/developer mode on
    # Windows, so copy the script there instead; elsewhere use a symlink.
    if is_windows; then
        maybe_sudo cp "$SCRIPT_DIR/bin/chameleon" "$INSTALL_DIR/cham"
        maybe_sudo chmod +x "$INSTALL_DIR/cham"
    else
        maybe_sudo ln -sf "$INSTALL_DIR/chameleon" "$INSTALL_DIR/cham"
    fi

    print_success "Installed chameleon to $INSTALL_DIR/chameleon"
    print_success "Created alias 'cham' -> chameleon"
}

# Create chameleon home directory
setup_cham_home() {
    if [[ ! -d "$CHAM_DIR" ]]; then
        mkdir -p "$CHAM_STORE"
        print_success "Created chameleon home directory: $CHAM_DIR"
    else
        print_info "Chameleon home directory already exists: $CHAM_DIR"
    fi
}

# Check if INSTALL_DIR is in PATH
check_path() {
    if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
        print_warning "$INSTALL_DIR is not in your PATH"
        echo ""

        # On Git Bash / MSYS2, ~/bin is added to PATH automatically at startup
        # once it exists — so a fresh terminal usually picks it up.
        if is_windows && [[ "$INSTALL_DIR" == "$HOME/bin" ]]; then
            print_info "Git Bash adds ~/bin to PATH on startup. Just open a new terminal."
            echo ""
            echo "If it still isn't found, add this to ~/.bashrc:"
            echo "  echo 'export PATH=\"\$HOME/bin:\$PATH\"' >> ~/.bashrc"
            echo "  source ~/.bashrc"
            echo ""
            return
        fi

        echo "Add it to your shell configuration:"
        echo ""

        # Detect shell
        local shell_name
        shell_name=$(basename "$SHELL")

        case "$shell_name" in
            bash)
                echo "  echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.bashrc"
                echo "  source ~/.bashrc"
                ;;
            zsh)
                echo "  echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.zshrc"
                echo "  source ~/.zshrc"
                ;;
            *)
                echo "  Add this to your shell config:"
                echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
                ;;
        esac
        echo ""
    fi
}

# Verify installation
verify_installation() {
    if [[ -f "$INSTALL_DIR/chameleon" ]] && [[ -x "$INSTALL_DIR/chameleon" ]]; then
        print_success "Installation verified!"
        echo ""

        # Try to run chameleon version
        if command -v chameleon &> /dev/null; then
            echo -e "${BOLD}Installed version:${NC}"
            chameleon version
        else
            echo -e "${BOLD}Installed version:${NC}"
            "$INSTALL_DIR/chameleon" version
        fi
    else
        print_error "Installation verification failed"
        exit 1
    fi
}

# Show post-install instructions
show_instructions() {
    echo ""
    echo -e "${BOLD}${GREEN}Installation complete!${NC}"
    echo ""
    echo -e "${BOLD}Quick Start:${NC}"
    echo "  1. Navigate to your project directory"
    echo "  2. Run 'cham init' to initialize"
    echo "  3. Run 'cham save <profile>' to save your .env"
    echo "  4. Run 'cham use <profile>' to switch profiles"
    echo ""
    echo "Run 'cham help' for more commands."
    echo ""
    echo -e "${YELLOW}⭐ Don't forget to leave a star on GitHub!${NC}"
    echo "   https://github.com/ayxsth/chameleon"
    echo ""
}

# Main installation flow
main() {
    detect_os
    print_info "Detected OS: $OS"
    check_existing
    install_chameleon
    setup_cham_home
    check_path
    verify_installation
    show_instructions
}

main "$@"
