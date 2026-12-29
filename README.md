# vimenhanced

Pretty Vim config in **100% Vimscript (Vim 9+ / Neovim)**: Catppuccin by default, 13 dark themes, fast startup, LSP intellisense, ESLint/Prettier fixes, split/vsplit commands, integrated terminal, line numbers, and no `~` noise.

Debian screenshot
<img width="1875" height="973" alt="imagen" src="https://github.com/user-attachments/assets/de902e43-36de-408c-b14a-631bba744070" />

Arch screenshot

## Features

- **Fast & native feel**: `lazyredraw`, `ttyfast`, tuned `updatetime`/`synmaxcol`, delayed diagnostics, and lazy-loaded heavy plugins.
- **Catppuccin by default** (Mocha) + 13 dark themes and switchable UI palettes.
- **Fullstack editing**: JavaScript, TypeScript/TSX, HTML, CSS/SCSS, Java, Python, Lua, Markdown, Bash/sh, PowerShell, Vimscript (syntax + sensible indent + completion).
- **Intellisense**: `vim-lsp` + `asyncomplete` + buffer/file/snippet completions (goto/hover/rename/diagnostics when a server is available).
- **ESLint/Prettier**: ALE diagnostics/fixers (`<leader>f`).
- **Split/vsplit by command & keymap**: `:Split` / `:Vsplit` (and empty variants) + keyboard shortcuts.
- **Terminal**: native split terminal (`:VTerm`/`:HTerm`/`:TermToggle`) and floating terminal (`vim-floaterm`).
- **Clean UI**: real line numbers on every line, no `~` on empty buffers, mode-aware statusline, Catppuccin-styled popup/search/diagnostics.
- **Subtle motion**: smooth scroll (when supported), centered search/scroll jumps, cursorline/yank pulse.

## Quick install

One-liner (downloads the repo config and installs plugins + LSP tools):

```bash
curl -fsSL https://raw.githubusercontent.com/Maurux01/vimenhanced/main/install.sh | bash
```

From a local clone:

```bash
./install.sh
./install.sh --only-config   # only copy .vimrc
./install.sh --no-servers    # skip LSP/ESLint server install
```

What it does:

1. Detects distro (Debian/Ubuntu, Arch, Fedora, Alpine, macOS/Homebrew) and installs `vim git curl node/npm unzip` as needed.
2. Installs `vim-plug`.
3. Backs up `~/.vimrc` to `~/.vimrc.bak` (once) and copies `.vimrc`.
4. Installs Vim plugins (`:PlugInstall --sync`, with a PTY fallback when piped).
5. Installs dev tools into `~/.local` (no sudo npm global root): `typescript`, `typescript-language-server`, `vscode-langservers-extracted`, `pyright`, `eslint`, `prettier`, `vim-language-server`, plus `sumneko-lua-language-server` and `eclipse-jdt-ls` (Java needs a JRE).

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Maurux01/vimenhanced/main/uninstall.sh | bash
```

Options:

```bash
./uninstall.sh --dry-run
./uninstall.sh --keep-plugins
./uninstall.sh --keep-servers
./uninstall.sh --keep-config
```

The uninstaller restores `~/.vimrc.bak` if present; otherwise it removes `~/.vimrc` only when it contains the vimenhanced marker.

## Keymaps & commands

Leader is Vim default (`\`) unless you changed it.

### Split / Vsplit

| Key / Command | Action |
| --- | --- |
| `<leader>sv` / `:Vsplit [file]` | Vertical split (current buffer or file) |
| `<leader>sh` / `:Split [file]` | Horizontal split |
| `<leader>vn` / `:VsplitNew` | New empty vertical split |
| `<leader>hn` / `:SplitNew` | New empty horizontal split |
| `<leader>sc` | Close window |
| `<leader>so` | Only current window |
| `<leader>sw` | Switch window (`<C-w>w`) |
| `<leader>s=` / `s>` / `s<` / `s+` / `s-` | Equalize / resize splits |

### Terminal

| Key / Command | Action |
| --- | --- |
| `<leader>vt` or `<leader>vs` / `:VTerm [cmd]` | Terminal in vertical split |
| `<leader>ht` or `<leader>ts` / `:HTerm [cmd]` | Terminal in horizontal split |
| `:Term [cmd]` | Terminal in current window |
| `<leader>tt` / `:TermToggle` | Toggle last terminal |
| `<leader>tc` / `:TermClose` | Kill last terminal |
| `<leader>T` | Toggle floating terminal (floaterm) |
| `<F7>` / `<F8>` / `<F9>` | New / next / previous floating terminal |
| `<leader>vx` | Kill floating terminal |
| `<Esc>` (terminal mode) | Leave terminal mode to Normal |
| `<C-q>` (terminal mode) | Close terminal window |

### Themes & palettes

| Key / Command | Action |
| --- | --- |
| `<leader>th` / `:ThemeNext` | Cycle 13 dark themes |
| `:Theme <name>` / `:ThemeHelp` | Set/list themes |
| `<leader>cp` / `:PaletteNext` | Cycle UI accent palettes |
| `:Palette <name>` / `:PaletteHelp` | Set/list palettes |

Themes: `catppuccin_mocha` (default), `catppuccin_macchiato`, `catppuccin_frappe`, `gruvbox`, `habamax`, `dracula`, `onedark`, `nord`, `gruvbox-material`, `everforest`, `sonokai`, `molokai`, `tokyonight`.

### Intellisense / LSP

| Key / Command | Action |
| --- | --- |
| `Tab` / `S-Tab` | Next/prev completion item (or snippet jump) |
| `Enter` | Accept completion |
| `Ctrl-Space` | Force completion |
| `gd` / `gr` / `K` | Definition / references / hover |
| `gs` / `gS` | Document / workspace symbols |
| `<leader>rn` / `<leader>ca` / `<leader>lf` | Rename / code action / format |
| `[g` / `]g` | Previous / next diagnostic |
| `:LspStatus` / `:LspInstallServer` | LSP status / install server |

### ESLint / formatting

| Key / Command | Action |
| --- | --- |
| `<leader>f` / `:EslintFix` | Fix current file (ESLint/Prettier via ALE) |
| `<leader>en` / `<leader>ep` | Next / previous ALE diagnostic |

### Editing / UI

| Key / Command | Action |
| --- | --- |
| `<leader><space>` | Clear search highlight + pulse |
| `n` / `N` | Search next/prev and center |
| `<C-d>/<C-u>/<C-f>/<C-b>` | Smooth-ish scroll + center (when supported) |

Auto-close: type `" ' ( [ {` and the pair closes automatically (`{<CR>` expands to a block).

## Language support

- **JS/TS/JSX/TSX**: syntax + `typescript-language-server` + ESLint/Prettier.
- **HTML/CSS/SCSS**: syntax + Emmet + omni completion (fast, no heavy LSP by default).
- **Python**: syntax + `pyright-langserver`.
- **Java**: syntax + `eclipse-jdt-ls` (requires JRE; installer tries to install it).
- **Lua**: `sumneko-lua-language-server`.
- **Markdown**: syntax (`vim-markdown`) + `marksman` LSP (when installed).
- **Bash/sh**: `bash-language-server` + `shellcheck` lint (when installed).
- **PowerShell**: syntax (`vim-ps1`); LSP via `:LspInstallServer powershell-languageserver` if you use PowerShell.
- **SQL**: `sql-language-server` (autocomplete/formatting basics when installed).
- **Vimscript**: `vim-language-server`.

## Troubleshooting

- `:PlugInstall` fails: check internet/GitHub and `git`.
- No colors: terminal may lack truecolor; try `:ThemeHabamax` (built-in) or a truecolor terminal.
- JS/TS intellisense missing: ensure `~/.local/bin` is in `PATH`, then run `:LspStatus` (open a `.js` file to trigger lazy-load).
- ESLint not running: install project deps (`npm i -D eslint`) or rely on the global `~/.local/bin/eslint` installed by the script.
- Java LSP missing: install a JRE/JDK and run `:LspInstallServer eclipse-jdt-ls`.

## Files

| File | Purpose |
| --- | --- |
| `.vimrc` | Main config (Vimscript) |
| `install.sh` | Installer (supports `curl | bash`) |
| `uninstall.sh` | Safe uninstaller (`--dry-run` supported) |
