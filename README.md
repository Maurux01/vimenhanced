# vimenhanced

**Catppuccin-first Vim setup for frontend + backend development.**  
Fast, clean, 100% Vimscript (Vim 9+ / Neovim) — built to feel like a modern IDE without losing Vim speed.

> Main theme: **Catppuccin Mocha** (`catppuccin_mocha`)  
> Leader: **`Space`** · Splits + terminal + file tree + LSP + format + run

Debian screenshot
<img width="1875" height="973" alt="imagen" src="https://github.com/user-attachments/assets/de902e43-36de-408c-b14a-631bba744070" />

Arch screenshot

## Why vimenhanced

- **Front + back ready:** JS/TS/TSX, HTML/CSS/SCSS, Python, Java, Lua, Markdown, Bash, PowerShell, SQL.
- **Catppuccin UI, consistent:** statusline, splits, popups, search, diagnostics and terminal follow the active Catppuccin palette.
- **Real coding workflow:** file tree, split/vsplit navigation, terminal toggle, run current file, project grep/find, sessions.
- **Smart completion:** LSP + async completion + buffer/file/snippets.
- **Which-key menu:** press `Space` to see available leader shortcuts.
- **Fast by default:** lazy-loaded plugins, tuned redraw/syntax limits, lightweight diagnostics.

## Quick install

```bash
curl -fsSL https://raw.githubusercontent.com/Maurux01/vimenhanced/main/install.sh | bash
```

Local clone:

```bash
./install.sh                 # all (front + back)
./install.sh --front         # JS/TS/HTML/CSS/Markdown
./install.sh --back          # Python/Java/Lua/Bash/SQL/Markdown
./install.sh --only-config   # only copy .vimrc
./install.sh --no-servers    # skip LSP/tooling install
```

## Quick start (inside Vim)

```text
Space        which-key menu     Space E        file tree
Space tt     terminal toggle    Space sv/sh    split / vsplit
Ctrl-h/j/k/l move splits        Alt-h/j/k/l    resize splits
Space f      format/fix         Space R        run current file
Space p      find file          Space g        grep project (rg)
Space th     change theme       Space ut       transparent bg
gd / K       go to def / hover  Space ss/sl    save/load session
```

The installer:
1. Installs system deps (distro-aware: Debian/Arch/Fedora/Alpine/macOS).
2. Installs `vim-plug` and plugins.
3. Backs up `~/.vimrc` to `~/.vimrc.bak` (once) and installs the config.
4. Installs dev tools into `~/.local` (npm + vim-lsp-settings servers).

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Maurux01/vimenhanced/main/uninstall.sh | bash
```

Options: `--dry-run`, `--keep-plugins`, `--keep-servers`, `--keep-config`.

## Main theme: Catppuccin

Catppuccin Mocha is the default and main theme. The UI palette is synced to Catppuccin for a coherent look.

| Action | Command / Key |
|---|---|
| Cycle themes | `Space th` / `:ThemeNext` |
| Set Catppuccin | `:Theme catppuccin_mocha` / `:ThemeCatppuccinMocha` |
| Catppuccin variants | `:Theme catppuccin_macchiato`, `:Theme catppuccin_frappe` |
| List themes | `:ThemeHelp` |
| Change UI accent palette | `Space cp` / `:PaletteNext` / `:Palette <name>` |

Available dark themes: `catppuccin_mocha` (default), `catppuccin_macchiato`, `catppuccin_frappe`, `gruvbox`, `habamax`, `dracula`, `onedark`, `nord`, `gruvbox-material`, `everforest`, `sonokai`, `molokai`, `tokyonight`.

## Keymaps (Leader = Space)

### Splits (window workflow)

| Key / Command | Action |
|---|---|
| `Space sv` / `:Vsplit [file]` | Vertical split |
| `Space sh` / `:Split [file]` | Horizontal split |
| `Space vn` / `:VsplitNew` | New empty vertical split |
| `Space hn` / `:SplitNew` | New empty horizontal split |
| `Ctrl-h/j/k/l` | Move between splits (normal + terminal) |
| `Alt-h/j/k/l` | Resize splits |
| `Space sc` / `Space so` / `Space sw` | Close / only / switch window |
| `Space s=` `s>` `s<` `s+` `s-` | Equalize / resize |

### Terminal

| Key / Command | Action |
|---|---|
| `Space tt` / `:TermToggle` | Toggle bottom terminal (keeps job running) |
| `Space tv` / `:TermToggle vertical` | Toggle vertical terminal |
| `Space ht` / `:HTerm [cmd]` | Open horizontal terminal |
| `Space vt` / `:VTerm [cmd]` | Open vertical terminal |
| `Space tc` / `:TermClose` | Kill terminal |
| `Space T` | Floating terminal (floaterm) |
| `Esc` (terminal mode) | Exit to Normal mode |
| `Ctrl-q` (terminal mode) | Close terminal window |

### Code (LSP / format / lint)

| Key / Command | Action |
|---|---|
| `Tab` / `S-Tab` / `Enter` | Completion navigate / accept |
| `Ctrl-Space` | Force completion |
| `gd` / `gr` / `K` | Definition / references / hover |
| `Space rn` / `Space ca` / `Space lf` | Rename / code action / format (LSP) |
| `[g` / `]g` | Prev / next diagnostic |
| `Space f` / `:Format` | Format/fix (ALE fixers, LSP fallback) |
| `Space en` / `Space ep` | Next/prev ALE diagnostic |
| `:LspStatus` / `:LspInstallServer` | Check/install LSP server |
| `:EnableWebLsp` / `:DisableWebLsp` | Opt-in HTML/CSS LSP (default is fast omni mode) |
| `Space ut` / `:TransparentToggle` | Toggle transparent background (for transparent terminals) |

### File tree / Search / Git

| Key / Command | Action |
|---|---|
| `Space E` / `:FileTree` | Toggle file tree (NERDTree; fallback: built-in `Lexplore`) |
| `Space F` / `:FileTreeFind` | Reveal current file in tree |
| `Space R` / `:Run` | Run current file in terminal split |
| `Space p` | Find file (`:find`, native) |
| `Space b` | Buffer list/select |
| `Space g` | Project grep (`rg` when available) |
| `Space ff/fg/fb/fh` | FZF files/grep/buffers/history (optional, after `:PlugInstall`) |
| `Space G` | Git status (fugitive, optional) |
| `Space co/cc` / `]q/[q` | Quickfix open/close/next/prev |

### Sessions

| Key / Command | Action |
|---|---|
| `Space ss` / `:SessionSave [name]` | Save window/layout session |
| `Space sl` / `:SessionLoad [name]` | Load session |

## Language support

| Stack | Support |
|---|---|
| JS / TS / React (TSX/JSX) | `typescript-language-server`, ESLint/Prettier, jsx-pretty, snippets |
| HTML / CSS / SCSS | Syntax + Emmet + omni (fast). Optional LSP via `:EnableWebLsp` |
| Python | `pyright` + format hooks (`ruff`/`black` if installed) |
| Java | `eclipse-jdt-ls` (JRE required) |
| Lua | `sumneko-lua-language-server` |
| Markdown | `vim-markdown` + `marksman` LSP |
| Bash/sh | `bash-language-server` + `shellcheck` |
| PowerShell | `vim-ps1` syntax (+ LSP installable) |
| SQL | `sql-language-server` |
| Vimscript | `vim-language-server` |

## Smoke test

```bash
bash scripts/smoke.sh
```

## Files

| File | Purpose |
|---|---|
| `.vimrc` | Main config (Vimscript) |
| `install.sh` | Installer (`curl | bash`, `--front/--back/--all`) |
| `uninstall.sh` | Safe uninstaller (`--dry-run`) |
| `scripts/smoke.sh` | Sanity checks |

## Troubleshooting

- **No true colors:** use a truecolor terminal or `:ThemeHabamax`.
- **Plugins missing:** run `:PlugInstall`.
- **LSP not starting:** open a supported file, then `:LspStatus`. Ensure `~/.local/bin` is in `PATH`.
- **ESLint not found:** run `npm i -D eslint` in your project (or use global install from installer).
- **Java LSP:** install JRE/JDK and run `:LspInstallServer eclipse-jdt-ls`.
- **Slow on huge files:** built-in limits (`synmaxcol`, `redrawtime`) keep Vim responsive.

## Notes

- Designed to stay fast and predictable.
- Default theme is intentionally **Catppuccin Mocha**.
- For project-specific behavior, use local `.editorconfig` / project tooling; vimenhanced stays generic.
