#!/usr/bin/env bash
# vimenhanced installer for Linux / macOS.
# Installs Vim, vim-plug, plugins, LSP servers and ESLint/Prettier, then copies .vimrc.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/Maurux01/vimenhanced/main/install.sh | bash
#   ./install.sh
#   ./install.sh --only-config
#   ./install.sh --no-servers
set -euo pipefail

RAW_BASE="https://raw.githubusercontent.com/Maurux01/vimenhanced/main"
ONLY_CONFIG=0
NO_SERVERS=0
NO_SYSTEM=0
PROFILE="all" # all | front | back

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Options:
  --all           Install front + back toolchain (default)
  --front         Install frontend toolchain (JS/TS/HTML/CSS/JSON/Markdown)
  --back          Install backend toolchain (Python/Java/Lua/Bash/SQL/PowerShell/Markdown)
  --only-config   Only copy .vimrc (skip system packages, plugins and LSP servers)
  --no-servers    Skip LSP servers / ESLint / Prettier installation
  --no-system     Skip system package installation
  --minimal       Backwards-compatible alias (same as --only-config --no-servers)
  -h, --help      Show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
    --all)         PROFILE="all" ;;
    --front)       PROFILE="front" ;;
    --back)        PROFILE="back" ;;
    --only-config) ONLY_CONFIG=1 ;;
    --no-servers)  NO_SERVERS=1 ;;
    --no-system)   NO_SYSTEM=1 ;;
    --minimal|--no-lsp) ONLY_CONFIG=1; NO_SERVERS=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

step() { printf '\n==> %s\n' "$1"; }
info() { printf '    %s\n' "$1"; }
warn() { printf 'WARNING: %s\n' "$1" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

# Detect piped execution: curl ... | bash has no script file on disk
SCRIPT_PATH="${BASH_SOURCE[0]}"
PIPED=0
if [[ "$SCRIPT_PATH" == "bash" || "$SCRIPT_PATH" == "-" || ! -f "$SCRIPT_PATH" ]]; then
  PIPED=1
fi

REPO_DIR=""
if [[ "$PIPED" == "0" ]]; then
  REPO_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
fi

DEST="$HOME/.vimrc"
TMP_SRC=""
cleanup() { [[ -n "$TMP_SRC" && -f "$TMP_SRC" ]] && rm -f "$TMP_SRC"; }
trap cleanup EXIT

if [[ "$PIPED" == "0" && -f "$REPO_DIR/.vimrc" ]]; then
  SRC="$REPO_DIR/.vimrc"
else
  step "Downloading .vimrc from $RAW_BASE"
  TMP_SRC="$(mktemp)"
  curl -fsSL "$RAW_BASE/.vimrc" -o "$TMP_SRC"
  SRC="$TMP_SRC"
fi

if [[ ! -f "$SRC" ]]; then
  echo "Missing .vimrc" >&2
  exit 1
fi

# ----------------------------------------------------------
# 1. System dependencies (Debian / Arch / Fedora / Alpine / macOS)
# ----------------------------------------------------------
detect_distro() {
  if [[ -f /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    local id="${ID:-unknown}" like="${ID_LIKE:-}"
    case "$id $like" in
      *arch*|*manjaro*|*endeavour*|*artix*|*cachyos*) echo "arch" && return 0 ;;
      *debian*|*ubuntu*|*mint*|*pop*|*kali*|*raspbian*) echo "debian" && return 0 ;;
      *fedora*|*rhel*|*centos*|*rocky*|*almalinux*) echo "fedora" && return 0 ;;
      *alpine*) echo "alpine" && return 0 ;;
    esac
  fi
  if have pacman; then echo "arch";
  elif have apt-get; then echo "debian";
  elif have dnf; then echo "fedora";
  elif have apk; then echo "alpine";
  else echo "unknown"; fi
}

SUDO=""
if [[ "$(id -u)" != "0" ]] && have sudo; then
  SUDO="sudo"
fi

install_packages() {
  local pkgs="$1"
  case "$2" in
    debian) $SUDO apt-get update && $SUDO apt-get install -y $pkgs ;;
    arch)   $SUDO pacman -Sy --noconfirm --needed $pkgs ;;
    fedora) $SUDO dnf install -y $pkgs ;;
    alpine) $SUDO apk add --no-cache $pkgs ;;
    brew)   brew install $pkgs ;;
  esac
}

install_java_best_effort() {
  have java && return 0
  local distro="$1"
  case "$distro" in
    debian) install_packages "default-jre-headless" debian || warn "Could not install Java; eclipse-jdt-ls (Java LSP) needs a JRE" ;;
    arch)   install_packages "jre-openjdk-headless" arch || warn "Could not install Java; eclipse-jdt-ls (Java LSP) needs a JRE" ;;
    fedora) install_packages "java-openjdk-headless" fedora || warn "Could not install Java; eclipse-jdt-ls (Java LSP) needs a JRE" ;;
    alpine) install_packages "openjdk21-jre-headless" alpine || warn "Could not install Java; eclipse-jdt-ls (Java LSP) needs a JRE" ;;
    *)      warn "Install a JRE to enable Java intellisense (eclipse-jdt-ls)" ;;
  esac
}

if [[ "$ONLY_CONFIG" == "0" && "$NO_SYSTEM" == "0" ]]; then
  if [[ "$(uname -s)" == "Darwin" ]]; then
    step "macOS detected: installing dependencies with Homebrew"
    if have brew; then
      install_packages "vim git curl node unzip" brew
    else
      warn "Homebrew not found. Install vim git curl node unzip manually."
    fi
  else
    DISTRO="$(detect_distro)"
    step "Distro detected: $DISTRO"
    case "$DISTRO" in
      debian) install_packages "vim git curl unzip nodejs npm" debian ;;
      arch)   install_packages "vim git curl unzip nodejs npm" arch ;;
      fedora) install_packages "vim git curl unzip nodejs npm" fedora ;;
      alpine) install_packages "vim git curl unzip nodejs npm" alpine ;;
      *)      warn "Unknown distro. Install manually: vim git curl unzip nodejs npm" ;;
    esac
    if [[ "$NO_SERVERS" == "0" ]]; then
      install_java_best_effort "$DISTRO"
    fi
  fi
fi

# ----------------------------------------------------------
# 2. Ensure ~/.local/bin is on PATH (both now and for future shells)
# ----------------------------------------------------------
LOCAL_BIN="$HOME/.local/bin"
if [[ ":$PATH:" != *":$LOCAL_BIN:"* ]]; then
  export PATH="$LOCAL_BIN:$PATH"
fi
if [[ "$ONLY_CONFIG" == "0" ]]; then
  for rc in "$HOME/.profile" "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [[ -f "$rc" ]] && ! grep -qF '.local/bin' "$rc"; then
      printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
      info "Added ~/.local/bin to PATH in $rc"
    fi
  done
fi

# ----------------------------------------------------------
# 3. vim-plug
# ----------------------------------------------------------
PLUG_BASE="$HOME/.vim"
PLUG="$PLUG_BASE/autoload/plug.vim"
if [[ "$(uname -s)" == "Darwin" && -d "$HOME/.config/nvim" ]]; then
  PLUG_BASE="$HOME/.config/nvim"
  PLUG="$PLUG_BASE/autoload/plug.vim"
fi
if [[ "$ONLY_CONFIG" == "0" ]]; then
  step "Installing vim-plug"
  if [[ ! -f "$PLUG" ]]; then
    curl -fLo "$PLUG" --create-dirs \
      https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  else
    info "vim-plug already installed."
  fi
fi

# ----------------------------------------------------------
# 4. Copy .vimrc to the right place
# ----------------------------------------------------------
step "Installing .vimrc"
if [[ -f "$DEST" && ! -f "$DEST.bak" ]]; then
  cp "$DEST" "$DEST.bak"
  info "Backup: $DEST -> $DEST.bak"
fi
cp "$SRC" "$DEST"
info "Copied .vimrc -> $DEST"

if [[ "$ONLY_CONFIG" == "1" ]]; then
  echo ""
  echo "Config only. Open Vim and run :PlugInstall (and install.sh without --only-config for LSP/ESLint)."
  exit 0
fi

# ----------------------------------------------------------
# 5. Install Vim plugins headlessly (PTY via script when piped)
# ----------------------------------------------------------
if have vim; then
  step "Installing Vim plugins (:PlugInstall)"
  if [[ -t 0 && -t 1 ]]; then
    vim -Nu "$DEST" +'PlugInstall --sync' +qall || warn ":PlugInstall had errors; run it inside Vim to inspect"
  elif [[ "$(uname -s)" == "Darwin" ]] && have script; then
    script -q /dev/null vim -Nu "$DEST" +'PlugInstall --sync' +qall >/dev/null 2>&1 \
      || warn ":PlugInstall had errors; run it inside Vim to inspect"
  elif have script; then
    script -qec "vim -Nu '$DEST' +'PlugInstall --sync' +qall" /dev/null >/dev/null 2>&1 \
      || warn ":PlugInstall had errors; run it inside Vim to inspect"
  else
    vim -Nu "$DEST" +'PlugInstall --sync' +qall </dev/null >/dev/null 2>&1 \
      || warn ":PlugInstall had errors; run it inside Vim to inspect"
  fi
else
  warn "vim not found. Open Vim later and run :PlugInstall"
fi

# ----------------------------------------------------------
# 6. LSP servers + ESLint/Prettier (user-local, no sudo/npm root)
# ----------------------------------------------------------
if [[ "$NO_SERVERS" == "0" ]]; then
  NPM_PKGS=()
  SETTINGS_SERVERS=()
  case "$PROFILE" in
    front)
      NPM_PKGS=(typescript typescript-language-server vscode-langservers-extracted eslint prettier vim-language-server)
      SETTINGS_SERVERS=(marksman)
      ;;
    back)
      NPM_PKGS=(pyright vim-language-server bash-language-server sql-language-server)
      SETTINGS_SERVERS=(sumneko-lua-language-server eclipse-jdt-ls marksman)
      ;;
    all)
      NPM_PKGS=(typescript typescript-language-server vscode-langservers-extracted pyright eslint prettier vim-language-server bash-language-server sql-language-server)
      SETTINGS_SERVERS=(sumneko-lua-language-server eclipse-jdt-ls marksman)
      ;;
  esac

  if have npm && [[ ${#NPM_PKGS[@]} -gt 0 ]]; then
    step "Installing LSP servers + tools into $HOME/.local (profile: $PROFILE)"
    npm install -g --prefix "$HOME/.local" "${NPM_PKGS[@]}" \
      || warn "npm install failed; check your Node version (>= 20 recommended)"
  else
    warn "npm not found: install Node.js/npm to enable LSP/completion tools"
  fi

  if have curl && (have unzip || have tar) && [[ ${#SETTINGS_SERVERS[@]} -gt 0 ]]; then
    step "Installing extra language servers (vim-lsp-settings)"
    SERVERS_DIR="$HOME/.local/share/vim-lsp-settings/servers"
    for srv in "${SETTINGS_SERVERS[@]}"; do
      target="$SERVERS_DIR/$srv"
      if [[ -x "$target/$srv" ]]; then
        info "$srv already installed."
        continue
      fi
      mkdir -p "$target"
      if curl -fsSL "https://raw.githubusercontent.com/mattn/vim-lsp-settings/master/installer/install-$srv.sh" \
         | (cd "$target" && sh); then
        info "$srv installed."
      else
        warn "Could not auto-install $srv; run :LspInstallServer $srv inside Vim"
      fi
    done
  fi

  if ! have rg; then
    warn "ripgrep (rg) not found: install it for fast project grep (Space g)."
  fi
  if ! have fzf; then
    info "Optional: install fzf for fuzzy finding."
  fi
fi

echo ""
echo "Done! (profile: $PROFILE) Open Vim and run :PlugStatus and :LspStatus to check installation."
echo "Default theme: Catppuccin Mocha (<leader>th to cycle, :ThemeHelp to list 13 dark themes)."
echo "Split/vsplit:  <leader>sh / <leader>sv    Terminal: <leader>T / <leader>vs"
echo "ESLint fix:    <leader>f                  LSP: gd (definition), K (hover), <leader>rn (rename)"
