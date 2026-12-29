#!/usr/bin/env bash
# vimenhanced uninstaller for Linux / macOS.
# Restores ~/.vimrc.bak (or removes ~/.vimrc if it belongs to vimenhanced)
# and removes plugins, theme state and LSP servers installed by install.sh.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/Maurux01/vimenhanced/main/uninstall.sh | bash
#   ./uninstall.sh --dry-run
set -euo pipefail

DRY_RUN=0
KEEP_PLUGINS=0
KEEP_SERVERS=0
KEEP_CONFIG=0

usage() {
  cat <<'EOF'
Usage: uninstall.sh [options]

Options:
  --dry-run      Show what would be removed without changing anything
  --keep-plugins Keep ~/.vim/plugged and vim-plug
  --keep-servers Keep LSP servers and ESLint/Prettier tools
  --keep-config  Keep ~/.vimrc untouched
  -h, --help     Show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run)      DRY_RUN=1 ;;
    --keep-plugins) KEEP_PLUGINS=1 ;;
    --keep-servers) KEEP_SERVERS=1 ;;
    --keep-config)  KEEP_CONFIG=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

step() { printf '\n==> %s\n' "$1"; }
info() { printf '    %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }
run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    info "[dry-run] $*"
  else
    "$@"
  fi
}

DEST="$HOME/.vimrc"
BACKUP="$DEST.bak"
VIM_DIR="$HOME/.vim"
if [[ "$(uname -s)" == "Darwin" && -d "$HOME/.config/nvim" ]]; then
  VIM_DIR="$HOME/.config/nvim"
fi

# ----------------------------------------------------------
# 1. Config file: restore backup, else remove only if ours
# ----------------------------------------------------------
if [[ "$KEEP_CONFIG" == "0" ]]; then
  step "Config"
  if [[ -f "$BACKUP" ]]; then
    info "Restoring $BACKUP -> $DEST"
    run cp "$BACKUP" "$DEST"
    run rm -f "$BACKUP"
  elif [[ -f "$DEST" ]] && grep -qi 'vimenhanced' "$DEST"; then
    info "Removing $DEST (vimenhanced marker found, no .bak available)"
    run rm -f "$DEST"
  elif [[ -f "$DEST" ]]; then
    info "Keeping $DEST (no vimenhanced marker, no .bak found)"
  else
    info "No $DEST found"
  fi
  run rm -f "$VIM_DIR/vimenhanced.theme"
fi

# ----------------------------------------------------------
# 2. Plugins (vim-plug + installed plugins)
# ----------------------------------------------------------
if [[ "$KEEP_PLUGINS" == "0" ]]; then
  step "Plugins"
  if [[ -d "$VIM_DIR/plugged" ]]; then
    info "Removing $VIM_DIR/plugged"
    run rm -rf "$VIM_DIR/plugged"
  fi
  if [[ -f "$VIM_DIR/autoload/plug.vim" ]]; then
    info "Removing $VIM_DIR/autoload/plug.vim"
    run rm -f "$VIM_DIR/autoload/plug.vim"
  fi
fi

# ----------------------------------------------------------
# 3. LSP servers and ESLint/Prettier (user-local only)
# ----------------------------------------------------------
if [[ "$KEEP_SERVERS" == "0" ]]; then
  step "LSP servers and JS tools"
  SERVERS_DIR="$HOME/.local/share/vim-lsp-settings/servers"
  for srv in sumneko-lua-language-server eclipse-jdt-ls marksman; do
    if [[ -d "$SERVERS_DIR/$srv" ]]; then
      info "Removing $SERVERS_DIR/$srv"
      run rm -rf "$SERVERS_DIR/$srv"
    fi
  done
  rmdir "$SERVERS_DIR" 2>/dev/null || true

  if have npm && [[ -d "$HOME/.local/lib/node_modules" ]]; then
    for pkg in typescript typescript-language-server vscode-langservers-extracted \
               pyright eslint prettier vim-language-server bash-language-server sql-language-server; do
      if [[ -d "$HOME/.local/lib/node_modules/$pkg" ]]; then
        info "Uninstalling npm package $pkg"
        if [[ "$DRY_RUN" == "1" ]]; then
          info "[dry-run] npm uninstall -g --prefix $HOME/.local $pkg"
        else
          npm uninstall -g --prefix "$HOME/.local" "$pkg" >/dev/null 2>&1 || true
        fi
      fi
    done
  fi
fi

echo ""
if [[ "$DRY_RUN" == "1" ]]; then
  echo "Dry run complete: nothing was changed."
else
  echo "vimenhanced uninstalled."
fi
