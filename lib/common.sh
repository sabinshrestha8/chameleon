#!/usr/bin/env bash

# chameleon - Common utilities
# Shared functions and variables for all chameleon scripts

# Version
CHAM_VERSION="1.0.0"

# Default paths
CHAM_DIR="${CHAM_HOME:-$HOME/.chameleon}"
CHAM_STORE="$CHAM_DIR/store"
CHAM_INSTALL_DIR="${CHAM_INSTALL_DIR:-/usr/local/bin}"

# Chameleon color palette 🦎
RED=$'\033[38;5;196m' GREEN=$'\033[38;5;118m' YELLOW=$'\033[38;5;220m'
BLUE=$'\033[38;5;39m' CYAN=$'\033[38;5;43m' PURPLE=$'\033[38;5;141m'
ORANGE=$'\033[38;5;208m' NC=$'\033[0m' BOLD=$'\033[1m'

# Print functions
print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1" >&2; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }

# Detect OS
detect_os() {
    case "$(uname -s)" in
        Darwin) OS="macOS" ;;
        Linux)  OS="Linux" ;;
        *)
            print_error "Unsupported operating system: $(uname -s)"
            exit 1
            ;;
    esac
}

# Get the project identifier (based on current directory)
get_project_id() {
    local dir="${1:-$(pwd)}"
    echo "$dir" | sed 's|/|_|g' | sed 's|^_||'
}

# Get project store directory
get_project_store() {
    local project_id
    project_id=$(get_project_id)
    echo "$CHAM_STORE/$project_id"
}

# Ensure chameleon directories exist
init_cham_dirs() {
    mkdir -p "$CHAM_STORE"
}
