#!/usr/bin/env bash
# SEAX Bootstrap Installer
# This script installs the SEAX minimal terminal OS layer on a fresh machine.
# Supports: Ubuntu/Debian, Arch Linux, Alpine, macOS

set -euo pipefail

# Colors for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

# Configuration
readonly SEAX_CONFIG_DIR="${HOME}/.config/seax"
readonly SEAX_CACHE_DIR="${HOME}/.cache/seax"
readonly SEAX_REPO_URL="https://github.com/kvasir-io/seax.git"

# --- Utility Functions ---

log_info() {
  echo -e "${BLUE}[INFO]${NC} $*"
}

log_success() {
  echo -e "${GREEN}[✓]${NC} $*"
}

log_warn() {
  echo -e "${YELLOW}[WARN]${NC} $*"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $*"
}

die() {
  log_error "$*"
  exit 1
}

# --- OS Detection ---

detect_os() {
  case "$(uname -s)" in
    Darwin)
      echo "macos"
      ;;
    Linux)
      if command -v lsb_release &>/dev/null; then
        local distro_id
        distro_id=$(lsb_release -si | tr '[:upper:]' '[:lower:]')
        case "$distro_id" in
          ubuntu|debian)
            echo "debian"
            ;;
          *arch*)
            echo "arch"
            ;;
          alpine)
            echo "alpine"
            ;;
          *)
            echo "unknown"
            ;;
        esac
      elif [[ -f /etc/os-release ]]; then
        local distro_id
        distro_id=$(grep '^ID=' /etc/os-release | cut -d= -f2 | tr -d '"' | tr '[:upper:]' '[:lower:]')
        case "$distro_id" in
          ubuntu|debian)
            echo "debian"
            ;;
          *arch*)
            echo "arch"
            ;;
          alpine)
            echo "alpine"
            ;;
          *)
            echo "unknown"
            ;;
        esac
      else
        echo "unknown"
      fi
      ;;
    *)
      echo "unsupported"
      ;;
  esac
}

# --- Package Manager Wrappers ---

install_package() {
  local package_name="$1"
  local os_type="$2"

  case "$os_type" in
    debian)
      log_info "Installing $package_name via apt..."
      sudo apt-get update >/dev/null 2>&1 || true
      sudo apt-get install -y "$package_name" >/dev/null
      ;;
    arch)
      log_info "Installing $package_name via pacman..."
      sudo pacman -Sy --noconfirm "$package_name" >/dev/null
      ;;
    alpine)
      log_info "Installing $package_name via apk..."
      sudo apk add --no-cache "$package_name" >/dev/null
      ;;
    macos)
      log_info "Installing $package_name via brew..."
      brew install "$package_name" >/dev/null 2>&1
      ;;
    *)
      die "Unsupported OS type: $os_type"
      ;;
  esac

  log_success "$package_name installed"
}

# --- Core Tools Installation ---

install_zsh() {
  if command -v zsh &>/dev/null; then
    log_success "zsh is already installed"
    return 0
  fi

  local os_type="$1"
  case "$os_type" in
    debian)
      install_package "zsh" "debian"
      ;;
    arch)
      install_package "zsh" "arch"
      ;;
    alpine)
      install_package "zsh" "alpine"
      ;;
    macos)
      install_package "zsh" "macos"
      ;;
  esac

  log_success "zsh installed"
}

install_git() {
  if command -v git &>/dev/null; then
    log_success "git is already installed"
    return 0
  fi

  local os_type="$1"
  case "$os_type" in
    debian)
      install_package "git" "debian"
      ;;
    arch)
      install_package "git" "arch"
      ;;
    alpine)
      install_package "git" "alpine"
      ;;
    macos)
      command -v brew &>/dev/null || die "Homebrew not installed. Install from https://brew.sh"
      install_package "git" "macos"
      ;;
  esac

  log_success "git installed"
}

install_mise() {
  if command -v mise &>/dev/null; then
    log_success "mise is already installed"
    return 0
  fi

  log_info "Installing mise..."
  curl -fsSL https://mise.jdx.dev/install.sh | sh >/dev/null 2>&1 || die "Failed to install mise"

  log_success "mise installed"
}

install_fzf() {
  if command -v fzf &>/dev/null; then
    log_success "fzf is already installed"
    return 0
  fi

  local os_type="$1"
  case "$os_type" in
    debian|arch|alpine)
      install_package "fzf" "$os_type"
      ;;
    macos)
      install_package "fzf" "macos"
      ;;
  esac

  log_success "fzf installed"
}

install_eza() {
  if command -v eza &>/dev/null; then
    log_success "eza is already installed"
    return 0
  fi

  log_info "Installing eza (modern ls replacement)..."
  case "$(uname -s)" in
    Linux)
      local arch
      arch=$(uname -m)
      local url
      url="https://github.com/eza-community/eza/releases/latest/download/eza_x86_64-unknown-linux-gnu.zip"
      if [[ "$arch" == "aarch64" ]]; then
        url="https://github.com/eza-community/eza/releases/latest/download/eza_aarch64-unknown-linux-gnu.zip"
      fi
      mkdir -p /tmp/eza_install
      cd /tmp/eza_install
      curl -fsSL "$url" -o eza.zip
      unzip -q eza.zip
      sudo mv eza /usr/local/bin/
      cd - >/dev/null
      rm -rf /tmp/eza_install
      ;;
    Darwin)
      install_package "eza" "macos"
      ;;
  esac

  log_success "eza installed"
}

install_bat() {
  if command -v bat &>/dev/null; then
    log_success "bat is already installed"
    return 0
  fi

  local os_type="$1"
  case "$os_type" in
    debian|arch|alpine)
      install_package "bat" "$os_type"
      ;;
    macos)
      install_package "bat" "macos"
      ;;
  esac

  log_success "bat installed"
}

# --- Configuration Setup ---

setup_seax_directories() {
  log_info "Setting up SEAX configuration directories..."
  mkdir -p "$SEAX_CONFIG_DIR"
  mkdir -p "$SEAX_CACHE_DIR"
  log_success "SEAX directories created"
}

setup_shell_commons() {
  log_info "Creating shared shell configuration..."

  cat > "$SEAX_CONFIG_DIR/shell_commons" <<'EOF'
# SEAX Shared Shell Configuration
# This file is sourced by both zsh and bash

# Enable mise integration
if command -v mise &>/dev/null; then
  eval "$(mise activate bash)" 2>/dev/null || true
fi

# Color support for grep
export GREP_OPTIONS='--color=auto'

# Set preferred editor
export EDITOR="${EDITOR:-vim}"
export VISUAL="${VISUAL:-vim}"

# History configuration
export HISTSIZE=10000
export SAVEHIST=10000
export HISTFILE="$HOME/.cache/seax/history"

# SEAX prompt (minimal aesthetic)
# Will be customized further in phase 2
alias ll='eza -la'
alias l='eza -la'
alias la='eza -la'
alias ls='eza'
EOF

  log_success "Shell commons created at $SEAX_CONFIG_DIR/shell_commons"
}

setup_zshrc() {
  log_info "Setting up .zshrc bootstrap..."

  cat > "$HOME/.zshrc" <<'EOF'
# SEAX zsh Bootstrap
# This file is minimal and delegates to SEAX core

# Load SEAX common configuration
if [[ -f ~/.config/seax/shell_commons ]]; then
  source ~/.config/seax/shell_commons
fi

# Enable completion
autoload -Uz compinit
compinit -C

# Basic keybindings
bindkey -e  # Emacs mode
set -o vi   # Optional: Vi mode

# SEAX Prompt (minimal)
PROMPT='%F{226}%~%f %F{240}»%f '
EOF

  log_success ".zshrc configured"
}

setup_bashrc() {
  log_info "Setting up .bashrc bootstrap..."

  cat >> "$HOME/.bashrc" <<'EOF'

# SEAX bash Bootstrap
if [[ -f ~/.config/seax/shell_commons ]]; then
  source ~/.config/seax/shell_commons
fi

# SEAX Prompt (minimal)
PS1='\[\033[38;5;226m\]\w\[\033[0m\] \[\033[38;5;240m\]»\[\033[0m\] '
EOF

  log_success ".bashrc configured"
}

setup_mise_config() {
  log_info "Creating default mise configuration..."

  cat > "$SEAX_CONFIG_DIR/mise.toml" <<'EOF'
# SEAX Global Toolset Configuration
# Define default tool versions and SRE utilities

[tools]
# Runtime versions
node = "20.latest"
ruby = "3.3.latest"
go = "1.22.latest"
python = "3.12.latest"

# CLI utilities
jq = "latest"
yq = "latest"
terraform = "latest"
kubectl = "latest"
EOF

  log_success "mise configuration created at $SEAX_CONFIG_DIR/mise.toml"
}

# --- Main Installation Flow ---

main() {
  echo -e "${BLUE}"
  cat <<'EOF'
  .oooooo..o  oooooooooooo oooooooooooo aaaaaaaa
 d8P'    `Y8  `888'     `8 `888'     `8 `888  `8
 Y88bo.       888         888         8 888
  `"Y8888o.   888oooo8    888oooo8    8 888
      `"Y88b  888    "    888    "    8 888
 oo     .d8P  888       o 888       o 8 888
 8""88888P'  o888ooooood8 o888ooooood8 o888o

 SEAX Minimal Terminal OS Bootstrap

EOF
  echo -e "${NC}"

  log_info "Starting SEAX bootstrap installation..."

  local os_type
  os_type=$(detect_os)
  log_info "Detected OS: $os_type"

  if [[ "$os_type" == "unsupported" ]]; then
    die "Your OS is not supported. Supported: macOS, Ubuntu/Debian, Arch Linux, Alpine"
  fi

  # Install core tools
  log_info "Installing core tools..."
  install_zsh "$os_type"
  install_git "$os_type"
  install_mise
  install_fzf "$os_type"
  install_eza "$os_type"
  install_bat "$os_type"

  # Setup configuration
  log_info "Configuring SEAX..."
  setup_seax_directories
  setup_shell_commons
  setup_zshrc
  setup_bashrc
  setup_mise_config

  echo ""
  log_success "SEAX bootstrap complete!"
  echo ""
  log_info "Next steps:"
  echo "  1. Restart your shell or run: exec zsh"
  echo "  2. Configure mise tools: mise install"
  echo "  3. Review SEAX config: cat ~/.config/seax/shell_commons"
  echo ""
  log_warn "Note: Phase 2 (CLI SEAX) implementation coming next"
  echo ""
}

main "$@"
