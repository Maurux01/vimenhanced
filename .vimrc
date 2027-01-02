" ============================================================
"  vimenhanced - 100% Vimscript (no Lua required, Vim 9+ / Neovim)
"  - Catppuccin Mocha by default + 13 dark themes (<leader>th)
"  - Switchable UI color palettes (:Palette, <leader>cp), saved between sessions
"  - Split / vsplit by command (:Split, :Vsplit) + Ctrl-h/j/k/l navigation
"  - Line numbers on every line, no ~ on empty lines
"  - Fullstack syntax: JS/TS/JSX/TSX/HTML/CSS/Java/Python/Lua/Markdown/Bash/PowerShell/Vim
"  - Intellisense: vim-lsp + asyncomplete (completion, hover, goto, rename)
"  - ESLint/ShellCheck via ALE (+ auto-fix on demand with <leader>f)
"  - Integrated terminal (:VTerm, :HTerm, :TermToggle) + floating (<leader>T)
"  - Auto-close "" '' {} [] ()
" ============================================================

" --- Basics ---
let mapleader = "\<Space>"
let maplocalleader = "\<Space>"

" Which-key (leader menu)
nnoremap <silent> <leader>      :<C-u>WhichKey '<Space>'<CR>
vnoremap <silent> <leader>      :<C-u>WhichKeyVisual '<Space>'<CR>
let g:which_key_use_floating_win = 0
let g:which_key_disable_default_offset = 1
let g:which_key_centered = 0
set nocompatible
syntax on
filetype plugin indent on
set encoding=utf-8
set backspace=indent,eol,start
set hidden
set history=1000
set undofile
set undolevels=10000
set updatetime=250
set timeoutlen=350
set ttimeout
set ttimeoutlen=30
set ignorecase
set smartcase
set incsearch
set hlsearch
" Yank/copy to system clipboard (i3/X11/Wayland)
if has('unnamedplus')
  set clipboard=unnamedplus
else
  set clipboard=unnamed
endif

" Persistent undo
let s:undo_dir = expand('~/.vim/undodir')
if has('win32') || has('win64')
  let s:undo_dir = expand('~/vimfiles/undodir')
endif
if !isdirectory(s:undo_dir)
  silent! call mkdir(s:undo_dir, 'p')
endif
let &undodir = s:undo_dir . '//'
" New splits open to the right / below (intuitive for code + terminal)
set splitright
set splitbelow
set equalalways
set winminwidth=5
set winwidth=30
set winminheight=1
set switchbuf=useopen,usetab
" Speed: skip redraws in macros/scripts and don't highlight huge minified lines
set lazyredraw
set ttyfast
set synmaxcol=160
set redrawtime=1500
set regexpengine=0
if has('nvim-0.10') || has('patch-9.0.0640')
  set smoothscroll
endif

" --- 1. Real line numbers on every line, no ~ on empty lines ---
set number
set norelativenumber
set numberwidth=4
set ruler
set showcmd
set scrolloff=5
set sidescrolloff=5
set mouse=a

" --- 2. Hide ~ on empty lines (and draw clean split separators) ---
set fillchars=eob:\ ,vert:│
augroup HideTildes
  autocmd!
  autocmd ColorScheme,VimEnter * highlight! link EndOfBuffer Ignore
  autocmd ColorScheme,VimEnter * highlight! link NonText Ignore
augroup END

" --- 3. Pretty look ---
if has('termguicolors')
  set termguicolors
endif
set background=dark
set cursorline
set laststatus=2
set showmode
set signcolumn=yes
set shortmess+=Ic
set belloff=all
set novisualbell
if has('gui_running')
  set guifont=Consolas:h11
  set lines=35 columns=110
endif

" --- 4. Plugins (Vimscript only, no Lua required) ---
" vim-plug bootstrap (Windows and Linux)
let s:plug_vim = expand('~/.vim/autoload/plug.vim')
let s:plug_dir = expand('~/.vim/plugged')
if has('win32') || has('win64')
  let s:plug_vim = expand('~/vimfiles/autoload/plug.vim')
  let s:plug_dir = expand('~/vimfiles/plugged')
endif
if empty(glob(s:plug_vim))
  if has('win32') || has('win64')
    silent! !powershell -NoProfile -Command "New-Item -ItemType Directory -Force $HOME/vimfiles/autoload | Out-Null; Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim -OutFile $HOME/vimfiles/autoload/plug.vim"
  else
    silent! !curl -fsSLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  endif
  augroup PlugBootstrap
    autocmd!
    autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
  augroup END
endif

if filereadable(s:plug_vim)
  try
    " Filetypes that get intellisense / fullstack syntax (loaded on demand)
    " NOTE: use g: vars because Plug evaluates its args in plug.vim's scope.
    let g:vimenhanced_dev_fts = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact',
          \ 'html', 'htmldjango', 'css', 'scss', 'sass', 'less', 'json', 'jsonc',
          \ 'java', 'python', 'lua', 'vim', 'sh', 'bash', 'zsh', 'ps1', 'ps1xml',
          \ 'yaml', 'toml', 'xml', 'markdown', 'markdown.mdx', 'dockerfile', 'sql']
    let g:vimenhanced_lsp_fts = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact',
          \ 'html', 'css', 'scss', 'sass', 'less', 'json', 'jsonc',
          \ 'java', 'python', 'lua', 'vim', 'sh', 'bash', 'markdown', 'ps1', 'sql', 'mysql']
    let g:vimenhanced_lint_fts = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'sh', 'bash']

    call plug#begin(s:plug_dir)
    " Dark-only themes (Catppuccin Mocha is the default)
    Plug 'catppuccin/vim', { 'as': 'catppuccin', 'branch': 'main' }
    Plug 'morhetz/gruvbox'
    Plug 'dracula/vim', { 'as': 'dracula' }
    Plug 'joshdick/onedark.vim'
    Plug 'arcticicestudio/nord-vim'
    Plug 'sainnhe/gruvbox-material'
    Plug 'sainnhe/everforest'
    Plug 'sainnhe/sonokai'
    Plug 'tomasr/molokai'
    Plug 'ghifarit53/tokyonight-vim'
    " Auto-close "" '' {} [] () (pure Vimscript, lightweight)
    Plug 'jiangmiao/auto-pairs'
    " Editing essentials (pure Vimscript)
    Plug 'tpope/vim-surround'
    Plug 'tpope/vim-commentary'
    Plug 'tpope/vim-repeat'
    " Fullstack syntax + color highlighting, loaded only for dev filetypes
    Plug 'pangloss/vim-javascript', { 'for': ['javascript', 'javascriptreact', 'typescript', 'typescriptreact'] }
    Plug 'HerringtonDarkholme/yats.vim', { 'for': ['typescript', 'typescriptreact'] }
    Plug 'maxmellon/vim-jsx-pretty', { 'for': ['javascriptreact', 'typescriptreact'] }
    Plug 'othree/html5.vim', { 'for': ['html', 'htmldjango'] }
    Plug 'hail2u/vim-css3-syntax', { 'for': ['css', 'scss', 'sass', 'less'] }
    Plug 'ap/vim-css-color', { 'for': ['css', 'scss', 'sass', 'less', 'html', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact'] }
    Plug 'vim-python/python-syntax', { 'for': ['python'] }
    Plug 'PProvost/vim-ps1', { 'for': ['ps1', 'ps1xml'] }
    Plug 'preservim/vim-markdown', { 'for': ['markdown', 'markdown.mdx'] }
    Plug 'mattn/emmet-vim', { 'for': ['html', 'css', 'scss', 'sass', 'less', 'javascriptreact', 'typescriptreact'] }
    " Fast code suggestions: LSP + async completion + snippets + file paths
    Plug 'prabirshrestha/asyncomplete.vim'
    Plug 'prabirshrestha/asyncomplete-buffer.vim'
    Plug 'prabirshrestha/asyncomplete-file.vim', { 'for': g:vimenhanced_dev_fts }
    Plug 'hrsh7th/vim-vsnip', { 'for': g:vimenhanced_dev_fts }
    Plug 'hrsh7th/vim-vsnip-integ', { 'for': g:vimenhanced_dev_fts }
    Plug 'rafamadriz/friendly-snippets', { 'for': g:vimenhanced_dev_fts }
    Plug 'prabirshrestha/vim-lsp', { 'for': g:vimenhanced_lsp_fts }
    Plug 'mattn/vim-lsp-settings', { 'for': g:vimenhanced_lsp_fts }
    Plug 'prabirshrestha/asyncomplete-lsp.vim', { 'for': g:vimenhanced_lsp_fts }
    " ESLint + fixers, loaded only for JS/TS buffers
    Plug 'dense-analysis/ale', { 'for': g:vimenhanced_lint_fts }
    " Floating terminal, loaded on first use
    Plug 'voldikss/vim-floaterm', { 'on': ['FloatermNew', 'FloatermToggle', 'FloatermShow', 'FloatermHide', 'FloatermKill', 'FloatermSend'] }
    " Git + fuzzy finder (optional, lazy)
    Plug 'tpope/vim-fugitive', { 'on': ['Git', 'G', 'Gstatus', 'Gblame', 'Gdiffsplit', 'Gvdiffsplit', 'Glog'] }
    Plug 'mhinz/vim-signify'
    Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
    Plug 'junegunn/fzf.vim', { 'on': ['Files', 'GFiles', 'Buffers', 'Rg', 'Lines', 'History'] }
    " File tree (lazy)
    Plug 'preservim/nerdtree', { 'on': ['NERDTreeToggle', 'NERDTreeFind', 'NERDTreeFocus'] }
    " Which-key style leader menu (Vimscript)
    Plug 'liuchengxu/vim-which-key', { 'on': ['WhichKey', 'WhichKey!'] }
    call plug#end()
  catch
    " plug.vim unreadable in this session (e.g. -u NONE): skip plugins
  endtry
endif

" --- 5. Dark-only themes + switchable UI palettes ---
" Catppuccin Mocha is the default. Cycle themes with <leader>th or :Theme <Tab>,
" list with :ThemeHelp. Switch UI accent palettes independently with :Palette
" <Tab> or <leader>cp, list with :PaletteHelp. Choices are saved between sessions.
" Each theme below is dark-only (background=dark is enforced).
let s:themes = ['catppuccin_mocha', 'catppuccin_macchiato', 'catppuccin_frappe',
      \ 'gruvbox', 'habamax', 'dracula', 'onedark', 'nord', 'gruvbox-material',
      \ 'everforest', 'sonokai', 'molokai', 'tokyonight']

" Theme options (must be set before :colorscheme)
let g:gruvbox_contrast_dark = 'hard'
let g:gruvbox_invert_selection = 0
let g:catppuccin_flavour = 'mocha'
let g:catppuccin_bold = 1
let g:catppuccin_italic = 1
let g:gruvbox_material_background = 'hard'
let g:gruvbox_material_foreground = 'original'
let g:everforest_background = 'hard'
let g:sonokai_style = 'andromeda'
let g:tokyonight_style = 'storm'
let g:onedark_termcolors = 256

" Per-theme palette. Statusline, mode labels, popup menu, search,
" diagnostics and terminal border all read from here, so the whole UI
" follows the active colorscheme (Catppuccin Mocha by default).
" Base keys: normal/insert/visual/replace/command/other/fg/st_bg/st_nc/pmenu_bg
" Extra keys: error/warning/info/hint/teal/mauve/peach/border/crust
let s:default_palette = {
      \ 'error': '#f38ba8', 'warning': '#f9e2af', 'info': '#89b4fa',
      \ 'hint': '#94e2d5', 'teal': '#94e2d5', 'mauve': '#cba6f7',
      \ 'peach': '#fab387', 'border': '#585b70', 'crust': '#11111b',
      \ }
let s:palettes = {
      \ 'catppuccin_mocha': {'normal': '#89b4fa', 'insert': '#a6e3a1', 'visual': '#cba6f7', 'replace': '#f38ba8', 'command': '#f9e2af', 'other': '#bac2de', 'fg': '#cdd6f4', 'st_bg': '#313244', 'st_nc': '#181825', 'pmenu_bg': '#313244', 'error': '#f38ba8', 'warning': '#f9e2af', 'info': '#89b4fa', 'hint': '#94e2d5', 'teal': '#94e2d5', 'mauve': '#cba6f7', 'peach': '#fab387', 'border': '#585b70', 'crust': '#11111b'},
      \ 'catppuccin_macchiato': {'normal': '#8aadf4', 'insert': '#a6da95', 'visual': '#c6a0f6', 'replace': '#ed8796', 'command': '#f5a97f', 'other': '#b7bdf8', 'fg': '#cad3f5', 'st_bg': '#363a4f', 'st_nc': '#1e2030', 'pmenu_bg': '#363a4f', 'error': '#ed8796', 'warning': '#eed49f', 'info': '#8aadf4', 'hint': '#8bd5ca', 'teal': '#8bd5ca', 'mauve': '#c6a0f6', 'peach': '#f5a97f', 'border': '#676e95', 'crust': '#181926'},
      \ 'catppuccin_frappe': {'normal': '#8caaee', 'insert': '#a6d189', 'visual': '#ca9ee6', 'replace': '#e78284', 'command': '#f4a261', 'other': '#b5bfe2', 'fg': '#c6d0f5', 'st_bg': '#414559', 'st_nc': '#303446', 'pmenu_bg': '#414559', 'error': '#e78284', 'warning': '#e5c890', 'info': '#8caaee', 'hint': '#81c8be', 'teal': '#81c8be', 'mauve': '#ca9ee6', 'peach': '#f4a261', 'border': '#737994', 'crust': '#23273a'},
      \ 'gruvbox':          {'normal': '#83a598', 'insert': '#b8bb26', 'visual': '#d3869b', 'replace': '#fb4934', 'command': '#fabd2f', 'other': '#a89984', 'fg': '#ebdbb2', 'st_bg': '#3c3836', 'st_nc': '#282828', 'pmenu_bg': '#3c3836', 'error': '#fb4934', 'warning': '#fabd2f', 'info': '#83a598', 'hint': '#8ec07c', 'teal': '#8ec07c', 'mauve': '#d3869b', 'peach': '#fe8019', 'border': '#665c54', 'crust': '#1d2021'},
      \ 'habamax':           {'normal': '#87afff', 'insert': '#a9dc76', 'visual': '#d19df0', 'replace': '#e06c75', 'command': '#e5c07b', 'other': '#9e9e9e', 'fg': '#eeeeee', 'st_bg': '#3a3a3a', 'st_nc': '#2a2a2a', 'pmenu_bg': '#3a3a3a'},
      \ 'dracula':           {'normal': '#bd93f9', 'insert': '#50fa7b', 'visual': '#ff79c6', 'replace': '#ff5555', 'command': '#f1fa8c', 'other': '#8be9fd', 'fg': '#f8f8f2', 'st_bg': '#44475a', 'st_nc': '#282a36', 'pmenu_bg': '#44475a', 'error': '#ff5555', 'warning': '#f1fa8c', 'info': '#8be9fd', 'hint': '#50fa7b'},
      \ 'onedark':           {'normal': '#61afef', 'insert': '#98c379', 'visual': '#c678dd', 'replace': '#e06c75', 'command': '#e5c07b', 'other': '#5c6370', 'fg': '#abb2bf', 'st_bg': '#3e4452', 'st_nc': '#282c34', 'pmenu_bg': '#3e4452', 'error': '#e06c75', 'warning': '#e5c07b', 'info': '#61afef', 'hint': '#56b6c2'},
      \ 'nord':              {'normal': '#88c0d0', 'insert': '#a3be8c', 'visual': '#b48ead', 'replace': '#bf616a', 'command': '#ebcb8b', 'other': '#81a1c1', 'fg': '#eceff4', 'st_bg': '#3b4252', 'st_nc': '#2e3440', 'pmenu_bg': '#3b4252', 'error': '#bf616a', 'warning': '#ebcb8b', 'info': '#88c0d0', 'hint': '#8fbcbb'},
      \ 'gruvbox-material':  {'normal': '#7daea3', 'insert': '#a9b665', 'visual': '#d3869b', 'replace': '#ea6962', 'command': '#d8a657', 'other': '#a89984', 'fg': '#d4be98', 'st_bg': '#3c3836', 'st_nc': '#1d2021', 'pmenu_bg': '#3c3836', 'error': '#ea6962', 'warning': '#d8a657', 'info': '#7daea3', 'hint': '#89b482'},
      \ 'everforest':        {'normal': '#7fbbb3', 'insert': '#a7c080', 'visual': '#d699b6', 'replace': '#e67e80', 'command': '#dbbc7f', 'other': '#859289', 'fg': '#d3c6aa', 'st_bg': '#3d484d', 'st_nc': '#2b3339', 'pmenu_bg': '#3d484d', 'error': '#e67e80', 'warning': '#dbbc7f', 'info': '#7fbbb3', 'hint': '#83c092'},
      \ 'sonokai':           {'normal': '#76cce0', 'insert': '#a7df78', 'visual': '#b39df3', 'replace': '#fc5d7c', 'command': '#e7c664', 'other': '#9aa8e3', 'fg': '#e1e3e4', 'st_bg': '#3b3841', 'st_nc': '#221f22', 'pmenu_bg': '#3b3841', 'error': '#fc5d7c', 'warning': '#e7c664', 'info': '#76cce0', 'hint': '#9ed072'},
      \ 'molokai':           {'normal': '#66d9ef', 'insert': '#a6e22e', 'visual': '#ae81ff', 'replace': '#f92672', 'command': '#e6db74', 'other': '#a59f85', 'fg': '#f8f8f2', 'st_bg': '#3b3a32', 'st_nc': '#1b1d1e', 'pmenu_bg': '#3b3a32', 'error': '#f92672', 'warning': '#e6db74', 'info': '#66d9ef', 'hint': '#a6e22e'},
      \ 'tokyonight':        {'normal': '#7aa2f7', 'insert': '#9ece6a', 'visual': '#bb9af7', 'replace': '#f7768e', 'command': '#e0af68', 'other': '#565f89', 'fg': '#c0caf5', 'st_bg': '#24283b', 'st_nc': '#1a1b26', 'pmenu_bg': '#24283b', 'error': '#f7768e', 'warning': '#e0af68', 'info': '#7aa2f7', 'hint': '#73daca'},
      \ }

" Custom accent palettes: add entries here before sourcing .vimrc, e.g.
" let g:vimenhanced_palettes = {'amber': {'normal': '#ffb000', 'insert': '#ffd580'}}
" Missing keys fall back to the active theme's palette / s:default_palette.
let g:vimenhanced_palettes = get(g:, 'vimenhanced_palettes', {})

" Persist the selected theme + palette across sessions
let s:theme_dir = expand('~/.vim')
let s:theme_file = expand('~/.vim/vimenhanced.theme')
if has('win32') || has('win64')
  let s:theme_dir = expand('~/vimfiles')
  let s:theme_file = expand('~/vimfiles/vimenhanced.theme')
endif

function! VimenhancedLoadThemeState() abort
  let l:state = {'theme': '', 'palette': '', 'transparent': ''}
  if filereadable(s:theme_file)
    for l:line in readfile(s:theme_file)
      if l:line =~# '^theme='
        let l:state.theme = substitute(l:line, '^theme=', '', '')
      elseif l:line =~# '^palette='
        let l:state.palette = substitute(l:line, '^palette=', '', '')
      elseif l:line =~# '^transparent='
        let l:state.transparent = substitute(l:line, '^transparent=', '', '')
      endif
    endfor
  endif
  return l:state
endfunction

function! VimenhancedSaveThemeState() abort
  try
    if !isdirectory(s:theme_dir)
      call mkdir(s:theme_dir, 'p')
    endif
    call writefile(['theme=' . g:vimenhanced_theme, 'palette=' . g:vimenhanced_palette, 'transparent=' . (get(g:, 'vimenhanced_transparent', 0) ? '1' : '0')], s:theme_file)
  catch
    " Read-only home or restricted permissions: keep going without saving
  endtry
endfunction

function! VimenhancedPaletteNames() abort
  return sort(keys(extend(copy(s:palettes), g:vimenhanced_palettes)))
endfunction

function! VimenhancedInKitty() abort
  return !empty($KITTY_WINDOW_ID) || $TERM =~? 'kitty'
endfunction

function! VimenhancedKittyTransparent() abort
  if !VimenhancedInKitty()
    return 0
  endif
  let l:conf = expand('~/.config/kitty/kitty.conf')
  if !filereadable(l:conf)
    return 0
  endif
  for l:line in readfile(l:conf)
    if l:line =~# '^\s*#'
      continue
    endif
    let l:m = matchlist(l:line, '^\s*background_opacity\s\+\([0-9.]\+\)')
    if !empty(l:m)
      return str2float(l:m[1]) < 0.999 ? 1 : 0
    endif
  endfor
  return 0
endfunction

let s:saved_state = VimenhancedLoadThemeState()
let g:vimenhanced_theme = get(g:, 'vimenhanced_theme', s:saved_state.theme)
if empty(g:vimenhanced_theme) || index(s:themes, g:vimenhanced_theme) < 0
  let g:vimenhanced_theme = 'catppuccin_mocha'
endif
let g:vimenhanced_palette = get(g:, 'vimenhanced_palette', s:saved_state.palette)
if empty(g:vimenhanced_palette)
  let g:vimenhanced_palette = g:vimenhanced_theme
endif
" Auto-detect transparency in kitty; otherwise keep saved/manual preference.
if VimenhancedInKitty()
  let g:vimenhanced_transparent = VimenhancedKittyTransparent()
else
  let g:vimenhanced_transparent = get(g:, 'vimenhanced_transparent', s:saved_state.transparent ==# '1' ? 1 : 0)
endif

" Resolve active palette: theme base + optional independent accent override.
function! VimenhancedPalette() abort
  let l:theme = has_key(s:palettes, g:vimenhanced_theme) ? g:vimenhanced_theme : 'habamax'
  let l:p = extend(copy(s:default_palette), s:palettes[l:theme])
  let l:key = get(g:, 'vimenhanced_palette', '')
  if !empty(l:key) && l:key !=# l:theme
    if has_key(g:vimenhanced_palettes, l:key)
      call extend(l:p, g:vimenhanced_palettes[l:key])
    elseif has_key(s:palettes, l:key)
      call extend(l:p, s:palettes[l:key])
    endif
  endif
  return l:p
endfunction

" NOTE: colorscheme clears ALL highlights, so Mode* + Pmenu + StatusLine
" + diagnostics + splits + terminal must be re-applied after :colorscheme.
function! VimenhancedHighlights() abort
  let l:p = VimenhancedPalette()
  execute 'highlight Pmenu      ctermfg=255 ctermbg=237 guifg=' . l:p.fg . ' guibg=' . l:p.pmenu_bg
  execute 'highlight PmenuSel   ctermfg=16  ctermbg=110 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.normal . ' gui=bold'
  execute 'highlight PmenuSbar  ctermbg=238 guibg=' . l:p.st_nc
  execute 'highlight PmenuThumb ctermbg=110 guibg=' . l:p.normal
  " Completion info popup (snippet/LSP docs) — distinct from Pmenu for readability
  execute 'highlight InfoPopup  ctermfg=255 ctermbg=236 guifg=' . l:p.fg . ' guibg=' . l:p.crust
  execute 'highlight PmenuKind  ctermfg=110 ctermbg=237 guifg=' . l:p.teal . ' guibg=' . l:p.pmenu_bg
  execute 'highlight PmenuKindSel ctermfg=16 ctermbg=110 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.normal . ' gui=bold'
  execute 'highlight PmenuExtra ctermfg=247 ctermbg=237 guifg=' . l:p.other . ' guibg=' . l:p.pmenu_bg
  execute 'highlight PmenuExtraSel ctermfg=16 ctermbg=110 guifg=' . l:p.st_nc . ' guibg=' . l:p.normal
  execute 'highlight PmenuMatch ctermfg=221 ctermbg=237 cterm=bold guifg=' . l:p.peach . ' guibg=' . l:p.pmenu_bg . ' gui=bold'
  execute 'highlight PmenuMatchSel ctermfg=221 ctermbg=110 cterm=bold guifg=' . l:p.command . ' guibg=' . l:p.normal . ' gui=bold'
  execute 'highlight CursorLineNr ctermfg=110 cterm=bold guifg=' . l:p.normal . ' gui=bold'
  execute 'highlight MatchParen cterm=bold gui=bold guifg=' . l:p.command . ' guibg=' . l:p.st_bg
  execute 'highlight ModeNormal  ctermfg=16 ctermbg=110 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.normal . ' gui=bold'
  execute 'highlight ModeInsert  ctermfg=16 ctermbg=150 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.insert . ' gui=bold'
  execute 'highlight ModeVisual  ctermfg=16 ctermbg=176 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.visual . ' gui=bold'
  execute 'highlight ModeReplace ctermfg=16 ctermbg=203 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.replace . ' gui=bold'
  execute 'highlight ModeCommand ctermfg=16 ctermbg=221 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.command . ' gui=bold'
  execute 'highlight ModeOther   ctermfg=16 ctermbg=247 cterm=bold guifg=' . l:p.crust . ' guibg=' . l:p.other . ' gui=bold'
  execute 'highlight StatusLine   term=NONE cterm=NONE gui=NONE ctermfg=255 ctermbg=237 guifg=' . l:p.fg . ' guibg=' . l:p.st_bg
  execute 'highlight StatusLineNC term=NONE cterm=NONE gui=NONE ctermfg=247 ctermbg=235 guifg=' . l:p.other . ' guibg=' . l:p.st_nc
  " Terminal windows use their own statusline highlight groups
  execute 'highlight StatusLineTerm   term=NONE cterm=NONE gui=NONE ctermfg=255 ctermbg=237 guifg=' . l:p.fg . ' guibg=' . l:p.st_bg
  execute 'highlight StatusLineTermNC term=NONE cterm=NONE gui=NONE ctermfg=247 ctermbg=235 guifg=' . l:p.other . ' guibg=' . l:p.st_nc
  " Split separators follow the palette
  execute 'highlight VertSplit   term=NONE cterm=NONE gui=NONE ctermfg=247 ctermbg=234 guifg=' . l:p.border . ' guibg=' . l:p.crust
  if has('nvim')
    execute 'highlight WinSeparator term=NONE cterm=NONE gui=NONE guifg=' . l:p.border . ' guibg=' . l:p.crust
    execute 'highlight TermCursor   ctermfg=16 ctermbg=150 guifg=' . l:p.crust . ' guibg=' . l:p.insert
  endif
  execute 'highlight Search     ctermfg=16 ctermbg=221 guifg=' . l:p.crust . ' guibg=' . l:p.command
  execute 'highlight IncSearch  ctermfg=16 ctermbg=110 guifg=' . l:p.crust . ' guibg=' . l:p.peach . ' gui=bold'
  " LSP diagnostics + references
  execute 'highlight lspError   guifg=' . l:p.error   . ' guibg=NONE ctermfg=203'
  execute 'highlight lspWarning guifg=' . l:p.warning . ' guibg=NONE ctermfg=221'
  execute 'highlight lspInfo    guifg=' . l:p.info    . ' guibg=NONE ctermfg=110'
  execute 'highlight lspHint    guifg=' . l:p.hint    . ' guibg=NONE ctermfg=150'
  execute 'highlight lspReference guifg=NONE guibg=' . l:p.st_bg . ' ctermbg=237'
  " ALE (ESLint) virtual text and highlights
  execute 'highlight ALEVirtualTextError   guifg=' . l:p.error   . ' ctermfg=203'
  execute 'highlight ALEVirtualTextWarning guifg=' . l:p.warning . ' ctermfg=221'
  execute 'highlight ALEVirtualTextInfo    guifg=' . l:p.info    . ' ctermfg=110'
  execute 'highlight ALEVirtualTextStyleError   guifg=' . l:p.error   . ' ctermfg=203'
  execute 'highlight ALEVirtualTextStyleWarning guifg=' . l:p.warning . ' ctermfg=221'
  execute 'highlight ALEError   guifg=' . l:p.error   . ' ctermfg=203 gui=undercurl cterm=underline'
  execute 'highlight ALEWarning guifg=' . l:p.warning . ' ctermfg=221 gui=undercurl cterm=underline'
  " Floating terminal (rounded Catppuccin border)
  execute 'highlight Floaterm       guifg=' . l:p.fg    . ' guibg=' . l:p.crust . ' ctermfg=255 ctermbg=234'
  execute 'highlight FloatermBorder guifg=' . l:p.border . ' guibg=' . l:p.crust . ' ctermfg=247 ctermbg=234'
  execute 'highlight FloatermTitle  guifg=' . l:p.teal  . ' guibg=' . l:p.crust . ' ctermfg=150 ctermbg=234 gui=bold'
  " Native :terminal window
  silent! execute 'highlight Terminal guifg=' . l:p.fg . ' guibg=' . l:p.crust . ' ctermfg=255 ctermbg=234'
  if has('nvim')
    execute 'highlight NormalFloat guifg=' . l:p.fg . ' guibg=' . l:p.crust
    execute 'highlight FloatBorder guifg=' . l:p.border . ' guibg=' . l:p.crust
  endif
  call VimenhancedApplyTransparency()
endfunction

function! VimenhancedApplyTransparency() abort
  if !get(g:, 'vimenhanced_transparent', 0)
    return
  endif
  " Keep syntax/colors but remove backgrounds so terminal transparency shows through
  for l:grp in ['Normal', 'NormalNC', 'SignColumn', 'LineNr', 'FoldColumn', 'Folded', 'NonText', 'EndOfBuffer', 'MsgArea', 'VertSplit', 'WinSeparator', 'StatusLine', 'StatusLineNC', 'StatusLineTerm', 'StatusLineTermNC', 'Terminal', 'TabLine', 'TabLineFill', 'TabLineSel', 'WinBar', 'WinBarNC']
    silent! execute 'highlight ' . l:grp . ' ctermbg=NONE guibg=NONE'
  endfor
  " Keep cursorline transparent
  silent! highlight CursorLine cterm=NONE gui=NONE ctermbg=NONE guibg=NONE
  silent! highlight CursorLineNr ctermbg=NONE guibg=NONE
  " Keep separators visible
  silent! highlight VertSplit cterm=NONE gui=NONE ctermbg=NONE guibg=NONE
  silent! highlight WinSeparator cterm=NONE gui=NONE ctermbg=NONE guibg=NONE
endfunction

function! VimenhancedToggleTransparency() abort
  let g:vimenhanced_transparent = get(g:, 'vimenhanced_transparent', 0) ? 0 : 1
  call VimenhancedHighlights()
  call VimenhancedSaveThemeState()
  echo 'transparent: ' . (g:vimenhanced_transparent ? 'on' : 'off')
endfunction

function! VimenhancedSetTransparency(on) abort
  let g:vimenhanced_transparent = a:on ? 1 : 0
  call VimenhancedHighlights()
  call VimenhancedSaveThemeState()
  echo 'transparent: ' . (g:vimenhanced_transparent ? 'on' : 'off')
endfunction

command! TransparentToggle call VimenhancedToggleTransparency()
command! TransparentOn  call VimenhancedSetTransparency(1)
command! TransparentOff call VimenhancedSetTransparency(0)
nnoremap <silent> <leader>ut :TransparentToggle<CR>
nnoremap <silent> <leader>us :setlocal spell!<CR>:echo 'spell: ' . (&spell ? 'on' : 'off')<CR>

augroup VimenhancedHighlights
  autocmd!
  autocmd ColorScheme * call VimenhancedHighlights()
augroup END

function! VimenhancedTheme(name, ...) abort
  if index(s:themes, a:name) < 0
    echoerr 'Unknown theme: ' . a:name . ' (see :ThemeHelp)'
    return
  endif
  " Passing 0 avoids overwriting the saved state on startup
  let l:save = get(a:000, 0, 1)
  let g:vimenhanced_theme = a:name
  let g:vimenhanced_palette = a:name
  " Keep catppuccin/vim flavour in sync with the selected Catppuccin variant
  if a:name =~# '^catppuccin_'
    let g:catppuccin_flavour = substitute(a:name, '^catppuccin_', '', '')
  endif
  set background=dark
  silent! execute 'colorscheme ' . a:name
  call VimenhancedHighlights()
  if l:save
    call VimenhancedSaveThemeState()
  endif
endfunction

function! VimenhancedNextTheme() abort
  let l:idx = index(s:themes, g:vimenhanced_theme)
  if l:idx < 0
    let l:idx = 0
  endif
  let l:next = s:themes[(l:idx + 1) % len(s:themes)]
  call VimenhancedTheme(l:next)
  echo 'theme: ' . l:next
endfunction

function! VimenhancedThemeComplete(arglead, cmdline, cursorpos) abort
  return filter(copy(s:themes), 'stridx(v:val, a:arglead) == 0')
endfunction

function! VimenhancedThemeHelp() abort
  echo 'Dark themes (' . len(s:themes) . '): ' . join(s:themes, ', ')
  echo 'Use :Theme <Tab> or <leader>th to cycle. Current: ' . g:vimenhanced_theme . ' | palette: ' . g:vimenhanced_palette
endfunction

function! VimenhancedPaletteApply(name) abort
  if !has_key(s:palettes, a:name) && !has_key(g:vimenhanced_palettes, a:name)
    echoerr 'Unknown palette: ' . a:name . ' (see :PaletteHelp)'
    return
  endif
  let g:vimenhanced_palette = a:name
  call VimenhancedHighlights()
  call VimenhancedSaveThemeState()
  echo 'palette: ' . a:name
endfunction

function! VimenhancedNextPalette() abort
  let l:names = VimenhancedPaletteNames()
  let l:idx = index(l:names, g:vimenhanced_palette)
  if l:idx < 0
    let l:idx = 0
  endif
  call VimenhancedPaletteApply(l:names[(l:idx + 1) % len(l:names)])
endfunction

function! VimenhancedPaletteComplete(arglead, cmdline, cursorpos) abort
  return filter(VimenhancedPaletteNames(), 'stridx(v:val, a:arglead) == 0')
endfunction

function! VimenhancedPaletteHelp() abort
  echo 'UI palettes: ' . join(VimenhancedPaletteNames(), ', ')
  echo 'Use :Palette <Tab> or <leader>cp to change accents without changing syntax colors. Current: ' . g:vimenhanced_palette
endfunction

" :Theme <name> (with <Tab> completion) + legacy shortcuts
command! -nargs=1 -complete=customlist,VimenhancedThemeComplete Theme call VimenhancedTheme(<q-args>)
command! ThemeGruvbox         call VimenhancedTheme('gruvbox')
command! ThemeCatppuccin      call VimenhancedTheme('catppuccin_mocha')
command! ThemeCatppuccinMocha call VimenhancedTheme('catppuccin_mocha')
command! ThemeCatppuccinMacchiato call VimenhancedTheme('catppuccin_macchiato')
command! ThemeCatppuccinFrappe    call VimenhancedTheme('catppuccin_frappe')
command! ThemeHabamax         call VimenhancedTheme('habamax')
command! ThemeDracula         call VimenhancedTheme('dracula')
command! ThemeOnedark         call VimenhancedTheme('onedark')
command! ThemeNord            call VimenhancedTheme('nord')
command! ThemeGruvboxMaterial call VimenhancedTheme('gruvbox-material')
command! ThemeEverforest      call VimenhancedTheme('everforest')
command! ThemeSonokai         call VimenhancedTheme('sonokai')
command! ThemeMolokai         call VimenhancedTheme('molokai')
command! ThemeTokyonight      call VimenhancedTheme('tokyonight')
command! ThemeHelp            call VimenhancedThemeHelp()
command! ThemeNext            call VimenhancedNextTheme()
nnoremap <silent> <leader>th :ThemeNext<CR>

" :Palette <name> changes UI accents (statusline, modes, popup,
" splits and terminal) independently of the syntax colorscheme
command! -nargs=1 -complete=customlist,VimenhancedPaletteComplete Palette call VimenhancedPaletteApply(<q-args>)
command! PaletteNext call VimenhancedNextPalette()
command! PaletteHelp call VimenhancedPaletteHelp()
nnoremap <silent> <leader>cp :PaletteNext<CR>

" Apply saved theme (silent until :PlugInstall downloads them)
silent! call VimenhancedTheme(g:vimenhanced_theme, 0)

" Current mode label: NORMAL / INSERT / VISUAL / V-LINE / V-BLOCK / etc.
function! StatusModeLabel() abort
  let l:m = mode()
  if l:m ==# 'n' | return 'NORMAL'
  elseif l:m ==# 'i' | return 'INSERT'
  elseif l:m ==# 'R' | return 'REPLACE'
  elseif l:m ==# 'v' | return 'VISUAL'
  elseif l:m ==# 'V' | return 'V-LINE'
  elseif l:m ==# "\<C-v>" | return 'V-BLOCK'
  elseif l:m ==# 's' || l:m ==# 'S' || l:m ==# "\<C-s>" | return 'SELECT'
  elseif l:m ==# 'c' | return 'COMMAND'
  elseif l:m ==# 't' | return 'TERMINAL'
  else | return 'NORMAL'
  endif
endfunction

" Full statusline builder. MUST run via %! (not %{...}) so that
" %#Group# color switches are parsed instead of printed literally.
" Pretty layout: [MODE] file [+] ... filetype | line:col % through file
function! VimenhancedStatusLine() abort
  let l:label = StatusModeLabel()
  if l:label ==# 'INSERT'
    let l:mode_hl = '%#ModeInsert#'
  elseif l:label ==# 'VISUAL' || l:label ==# 'V-LINE' || l:label ==# 'V-BLOCK' || l:label ==# 'SELECT'
    let l:mode_hl = '%#ModeVisual#'
  elseif l:label ==# 'REPLACE'
    let l:mode_hl = '%#ModeReplace#'
  elseif l:label ==# 'COMMAND'
    let l:mode_hl = '%#ModeCommand#'
  elseif l:label ==# 'TERMINAL'
    let l:mode_hl = '%#ModeOther#'
  else
    let l:mode_hl = '%#ModeNormal#'
  endif
  let l:icon = 'VIM'
  let l:fname = expand('%:t') !=# '' ? expand('%:t') : '[No Name]'
  let l:modified = &modified ? '  ●' : ''
  let l:readonly = &readonly ? '  🔒' : ''
  let l:ft = &filetype !=# '' ? &filetype : '—'
  return l:mode_hl . '  ' . l:icon . ' ' . l:label . '  ' . '%*'
        \ . '  ' . l:fname . l:modified . l:readonly . '  '
        \ . '%=' . '  ' . l:ft . '  │  '
        \ . line('.') . ':' . col('.') . '  │  ' . line('$') . 'L  '
endfunction

" Redraw the statusline as soon as the mode changes
augroup StatusModeRefresh
  autocmd!
  if exists('##ModeChanged')
    autocmd ModeChanged * redrawstatus
  else
    autocmd InsertEnter,InsertLeave,CmdlineEnter,CmdlineLeave * redrawstatus
  endif
augroup END

set statusline=%!VimenhancedStatusLine()


" --- 7. Syntax highlight extras ---
syntax enable
set showmatch
set matchtime=2
set hlsearch
set incsearch
" Search highlight is palette-aware (VimenhancedHighlights)

augroup FiletypeIndent
  autocmd!
  autocmd FileType python,javascript,typescript,javascriptreact,typescriptreact,jsx,tsx,go,rust,c,cpp,java,lua,sh,bash,vim,html,htmldjango,css,scss,sass,less,vue,svelte,json,jsonc,yaml,toml,dockerfile setlocal shiftwidth=2 tabstop=2 expandtab
augroup END

augroup VimenhancedProse
  autocmd!
  autocmd BufNewFile,BufRead *.txt,*.text setfiletype text
  autocmd FileType markdown,markdown.mdx,text,gitcommit setlocal wrap linebreak nolist
  autocmd FileType markdown,markdown.mdx,text,gitcommit setlocal spelllang=es,en
  autocmd FileType markdown,markdown.mdx,text,gitcommit setlocal spell
  autocmd FileType markdown,markdown.mdx,text setlocal textwidth=0 colorcolumn=
  autocmd FileType markdown,markdown.mdx,text setlocal comments=fb:*,fb:-,fb:+,n:>
  autocmd FileType markdown,markdown.mdx,text setlocal formatoptions+=tcron
augroup END

" Fullstack conveniences: Emmet for HTML/CSS/JSX (<C-y>, expands snippets)
let g:user_emmet_leader_key = '<C-y>'
let g:user_emmet_settings = {
      \ 'javascript.jsx': {'extends': 'jsx'},
      \ 'typescript.tsx': {'extends': 'jsx'},
      \ }

" Frontend syntax tweaks (fast, lazy-loaded plugins)
let g:vim_jsx_pretty_colorful_config = 1
let g:vim_markdown_folding_disabled = 1
let g:vim_markdown_conceal = 0
let g:vim_markdown_conceal_code_blocks = 0
let g:vim_markdown_frontmatter = 1

" --- 8. Pretty native autocomplete (no plugins) ---
set complete=.,w,b,u,t
set completeopt=menu,menuone,noinsert,noselect,popup
set pumheight=10
if exists('+completepopup')
  " Info popup for snippet/LSP item docs: aligned to menu, bounded size, themed.
  set completepopup=align:menu,border:on,highlight:InfoPopup,width:60,height:12
endif
if exists('+pumborder')
  set pumborder=rounded
endif

set wildmenu
set wildmode=longest:full,full
if exists('+wildoptions')
  set wildoptions=pum,tagfile
endif
set path+=**
set wildignore+=*/node_modules/*,*/.git/*,*/dist/*,*/build/*,*/target/*,*/__pycache__/*,*.pyc,*/.venv/*,*/venv/*,*/.next/*

" Fast project search (uses ripgrep when available)
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case\ --hidden
  set grepformat=%f:%l:%c:%m,%f:%l:%m
endif

" Native project navigation (works without plugins; fzf.vim enhances when installed)
nnoremap <leader>p :find<Space>
function! VimenhancedBufDelete() abort
  let l:buf = bufnr('%')
  if bufnr('#') > 0 && buflisted(bufnr('#')) && bufnr('#') != l:buf
    buffer #
  else
    bprevious
  endif
  if bufnr('%') == l:buf
    enew
  endif
  if bufexists(l:buf) && buflisted(l:buf)
    execute 'silent! bdelete ' . l:buf
  endif
endfunction

nnoremap <leader>bb :ls<CR>:b<Space>
nnoremap <leader>bs :ls<CR>:sb<Space>
nnoremap <leader>bv :ls<CR>:vert sb<Space>
nnoremap <silent> <leader>bd :call VimenhancedBufDelete()<CR>
nnoremap <silent> ]b :bnext<CR>
nnoremap <silent> [b :bprevious<CR>
nnoremap <leader>g :silent grep!<Space>
nnoremap <silent> <leader>co :copen<CR>
nnoremap <silent> <leader>cc :cclose<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprev<CR>
nnoremap <silent> <leader>lo :lopen<CR>
nnoremap <silent> <leader>lc :lclose<CR>
nnoremap <silent> ]l :lnext<CR>
nnoremap <silent> [l :lprev<CR>
" FZF (if installed via :PlugInstall)
nnoremap <silent> <leader>ff :Files<CR>
nnoremap <silent> <leader>fg :Rg<CR>
nnoremap <silent> <leader>fb :Buffers<CR>
nnoremap <silent> <leader>fh :History<CR>
nnoremap <silent> <leader>G  :Git<CR>
nnoremap <silent> <leader>gw :silent grep! "\b<C-r><C-w>\b"<CR>:copen<CR>

" Git signs (vim-signify)
let g:signify_sign_add               = '+'
let g:signify_sign_delete            = '_'
let g:signify_sign_delete_first_line = '‾'
let g:signify_sign_change            = '~'
let g:signify_priority               = 9

" --- File tree ---
" NERDTree when installed; fallback to built-in netrw
let g:NERDTreeShowHidden = 1
let g:NERDTreeMinimalUI = 1
let g:NERDTreeQuitOnOpen = 0
let g:NERDTreeWinSize = 32
let g:NERDTreeIgnore = ['^\.git$', '^node_modules$', '^dist$', '^build$', '^__pycache__$', '\.pyc$']
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_browse_split = 0
let g:netrw_winsize = 25

function! VimenhancedFileTree() abort
  if exists(':NERDTreeToggle') == 2
    NERDTreeToggle
  else
    Lexplore
  endif
endfunction

function! VimenhancedFileTreeFind() abort
  if exists(':NERDTreeFind') == 2
    NERDTreeFind
  else
    execute 'Lexplore ' . expand('%:p:h')
  endif
endfunction

command! FileTree call VimenhancedFileTree()
command! FileTreeFind call VimenhancedFileTreeFind()
nnoremap <silent> <leader>E :FileTree<CR>
nnoremap <silent> <leader>F :FileTreeFind<CR>

augroup FiletypeOmni
  autocmd!
  autocmd FileType python     setlocal omnifunc=python3complete#Complete
  autocmd FileType javascript,typescript,javascriptreact,typescriptreact,css,scss,sass,less,html,json,jsonc,markdown,sh,bash,zsh setlocal omnifunc=syntaxcomplete#Complete
  autocmd FileType vim        setlocal omnifunc=vimcomplete#Complete
  autocmd FileType c,cpp      setlocal omnifunc=ccomplete#Complete
  autocmd FileType xml        setlocal omnifunc=xmlcomplete#Complete
augroup END

" asyncomplete.vim: LSP + buffer completions in the native popup.
" Keep completeopt under vimenhanced's control for a consistent look.
let g:asyncomplete_auto_popup = 1
let g:asyncomplete_auto_completeopt = 0
let g:asyncomplete_popup_delay = 30
let g:asyncomplete_remove_duplicates = 1
let g:asyncomplete_smart_completion = 1
let g:asyncomplete_min_chars = 1
function! VimenhancedRegisterAsyncSources() abort
  if !exists('*asyncomplete#register_source')
    return
  endif
  silent! runtime! autoload/asyncomplete/sources/buffer.vim
  silent! runtime! autoload/asyncomplete/sources/file.vim
  try
    if index(asyncomplete#get_source_names(), 'buffer') == -1 && exists('*asyncomplete#sources#buffer#completor')
      call asyncomplete#register_source({
            \ 'name': 'buffer',
            \ 'allowlist': ['*'],
            \ 'completor': function('asyncomplete#sources#buffer#completor'),
            \ 'config': { 'max_buffer_size': 5000000, 'min_word_len': 2 },
            \ 'priority': 1,
            \ })
    endif
  catch
  endtry
  try
    if index(asyncomplete#get_source_names(), 'file') == -1 && exists('*asyncomplete#sources#file#completor')
      call asyncomplete#register_source({
            \ 'name': 'file',
            \ 'allowlist': ['*'],
            \ 'completor': function('asyncomplete#sources#file#completor'),
            \ 'priority': 10,
            \ })
    endif
  catch
  endtry
endfunction
augroup VimenhancedAsyncCompleteSetup
  autocmd!
  autocmd User asyncomplete_setup call VimenhancedRegisterAsyncSources()
  autocmd VimEnter * call timer_start(20, {-> VimenhancedRegisterAsyncSources()})
  autocmd FileType javascript,javascriptreact,typescript,typescriptreact,python,java,html,css,scss,sass,less,json,jsonc,vue,markdown,sh,bash,zsh,ps1,lua,yaml,toml,sql,mysql call VimenhancedRegisterAsyncSources()
augroup END

" VSCode-style snippets (LSP + friendly-snippets), pure Vimscript
let g:vsnip_filetypes = {}
let g:vsnip_filetypes.javascriptreact = ['javascript']
let g:vsnip_filetypes.typescriptreact = ['typescript']
let g:vsnip_filetypes.scss = ['css']
let g:vsnip_filetypes.less = ['css']

" Tab / Shift-Tab / Enter (native + asyncomplete + snippet jumps)
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : (exists('*vsnip#jumpable') && vsnip#jumpable(1) ? "\<Plug>(vsnip-jump-next)" : "\<Tab>")
smap <expr> <Tab>       vsnip#jumpable(1) ? "\<Plug>(vsnip-jump-next)" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : (exists('*vsnip#jumpable') && vsnip#jumpable(-1) ? "\<Plug>(vsnip-jump-prev)" : "\<S-Tab>")
smap <expr> <S-Tab>     vsnip#jumpable(-1) ? "\<Plug>(vsnip-jump-prev)" : "\<S-Tab>"
inoremap <expr> <C-j>   exists('*vsnip#expandable') && vsnip#expandable() ? "\<Plug>(vsnip-expand)" : "\<C-j>"
smap <expr> <C-j>       vsnip#expandable() ? "\<Plug>(vsnip-expand)" : "\<C-j>"
inoremap <expr> <CR>    pumvisible() ? "\<C-y>" : "\<CR>"
inoremap <expr> <Down>  pumvisible() ? "\<C-n>" : "\<Down>"
inoremap <expr> <Up>    pumvisible() ? "\<C-p>" : "\<Up>"
if exists('*asyncomplete#force_refresh')
  inoremap <silent> <C-Space> <Cmd>call asyncomplete#force_refresh()<CR>
else
  inoremap <C-Space> <C-n>
endif

augroup ClosePreview
  autocmd!
  autocmd CompleteDone * if !pumvisible() | pclose | endif
augroup END

" Highlight yanked text (Neovim)
if has('nvim')
  augroup VimenhancedYankHighlight
    autocmd!
    autocmd TextYankPost * silent! lua pcall(vim.hl.on_yank, {higroup='IncSearch', timeout=120})
  augroup END
endif

" --- 9. Auto-close "" '' {} [] () ---
" Main engine: auto-pairs plugin (pure Vimscript).
" Fallback below only loads if the plugin is missing (fresh install
" before first :PlugInstall), so typing quotes/brackets never breaks.
let g:AutoPairsFlyMode = 0
let g:AutoPairsShortcutFastWrap = '<C-e>'
let g:AutoPairsMapBS = 1
let g:AutoPairsMapCh = 0

if !exists('g:AutoPairsLoaded')
  inoremap <silent> " ""<Left>
  inoremap <silent> ' ''<Left>
  inoremap <silent> ( ()<Left>
  inoremap <silent> [ []<Left>
  inoremap <silent> { {}<Left>
  inoremap <silent> {<CR> {<CR>}<ESC>O
endif

" --- 9b. Subtle UI motion (native, no plugin) ---
" Smooth scrolling for Vim 9+ with +smoothscroll; safe fallback otherwise.
if exists('+smoothscroll')
  nnoremap <silent> <C-d> <C-d>zz
  nnoremap <silent> <C-u> <C-u>zz
  nnoremap <silent> <C-f> <C-f>zz
  nnoremap <silent> <C-b> <C-b>zz
endif
nnoremap <silent> n nzzzv
nnoremap <silent> N Nzzzv
" Animated cursorline pulse on mode change (uses timers, Vim 8+/Neovim)
let s:pulse_timer = -1
function! VimenhancedPulse() abort
  if !has('timers') || &buftype ==# 'nofile' || get(g:, 'vimenhanced_transparent', 0)
    return
  endif
  if s:pulse_timer != -1
    silent! call timer_stop(s:pulse_timer)
  endif
  let l:base = VimenhancedPalette()
  let l:pulse_bg = get(l:base, 'st_bg', '#313244')
  execute 'highlight CursorLine guibg=' . l:pulse_bg
  let s:pulse_timer = timer_start(90, {-> VimenhancedHighlights()})
endfunction
let s:yank_match = -1
function! VimenhancedYankPulse() abort
  if !has('timers') || &buftype ==# 'nofile'
    return
  endif
  if !exists('v:event') || get(v:event, 'operator', '') !=# 'y'
    return
  endif
  if s:yank_match != -1
    silent! call matchdelete(s:yank_match)
  endif
  let l:base = VimenhancedPalette()
  execute 'highlight YankPulse guifg=' . get(l:base,'crust','#11111b') . ' guibg=' . get(l:base,'teal','#94e2d5') . ' gui=bold'
  let s:yank_match = matchaddpos('YankPulse', [line('.')], 20)
  call timer_start(120, {-> s:ClearYankPulse()})
endfunction
function! s:ClearYankPulse() abort
  if s:yank_match != -1
    silent! call matchdelete(s:yank_match)
    let s:yank_match = -1
  endif
endfunction
augroup VimenhancedPulse
  autocmd!
  if exists('##ModeChanged')
    autocmd ModeChanged *:i,*:v,*:V,*:\x16,*:n call VimenhancedPulse()
  endif
  if exists('##TextYankPost')
    autocmd TextYankPost * silent! call VimenhancedYankPulse()
  endif
augroup END
" Brief search flash / clear
nnoremap <silent> <leader><space> :nohlsearch<Bar>call VimenhancedPulse()<CR>

" --- 10. Intellisense (vim-lsp + vim-lsp-settings + asyncomplete) ---
" Servers are installed by install.sh (~/.local/bin + ~/.local/share/vim-lsp-settings/servers).
" Extra servers on demand: :LspInstallServer <name> (see :VimenhancedServers).
let g:lsp_diagnostics_enabled = 1
let g:lsp_diagnostics_echo_cursor = 1
let g:lsp_diagnostics_signs_enabled = 1
let g:lsp_diagnostics_signs_error = {'text': '✗'}
let g:lsp_diagnostics_signs_warning = {'text': '!'}
let g:lsp_diagnostics_signs_information = {'text': 'i'}
let g:lsp_diagnostics_signs_hint = {'text': '·'}
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_document_highlight_enabled = 0
let g:lsp_fold_enabled = 0
let g:lsp_preview_float = 1
let g:lsp_insert_text_enabled = 1
let g:lsp_text_edit_enabled = 1
let g:lsp_diagnostics_highlights_delay = 120
let g:lsp_diagnostics_signs_delay = 120
let g:lsp_diagnostics_virtual_text_delay = 120
if has('textprop') || has('nvim-0.5')
  let g:lsp_semantic_enabled = 0
endif

" Keep intellisense active even for standalone files without package.json
if !exists('g:lsp_settings')
  let g:lsp_settings = {}
endif
" Speed: disable slow servers for plain HTML/CSS (syntax+omni is instant)
let g:lsp_settings_filetype_html = []
let g:lsp_settings_filetype_css = []
let g:lsp_settings_filetype_scss = []
let g:lsp_settings_filetype_sass = []
let g:lsp_settings_filetype_less = []
if !has_key(g:lsp_settings, 'typescript-language-server')
  let g:lsp_settings['typescript-language-server'] = {}
endif
if !has_key(g:lsp_settings['typescript-language-server'], 'blocklist')
  let g:lsp_settings['typescript-language-server']['blocklist'] = []
endif
" Point typescript-language-server at the user-local TypeScript installed by install.sh
if !has_key(g:lsp_settings['typescript-language-server'], 'initialization_options')
  let g:lsp_settings['typescript-language-server']['initialization_options'] = {
        \ 'tsserver': {'path': expand('~/.local/lib/node_modules/typescript/lib/tsserver.js')},
        \ 'preferences': {
        \   'includeInlayParameterNameHints': 'all',
        \   'includeInlayVariableTypeHints': v:true,
        \   'includeInlayFunctionParameterTypeHints': v:true,
        \ },
        \ }
endif

" One preferred server per language (no conflicting servers)
let g:lsp_settings_filetype_javascript       = ['typescript-language-server']
let g:lsp_settings_filetype_typescript       = ['typescript-language-server']
let g:lsp_settings_filetype_javascriptreact  = ['typescript-language-server']
let g:lsp_settings_filetype_typescriptreact  = ['typescript-language-server']
let g:lsp_settings_filetype_html             = []
let g:lsp_settings_filetype_css              = []
let g:lsp_settings_filetype_scss             = []
let g:lsp_settings_filetype_sass             = []
let g:lsp_settings_filetype_less             = []
let g:lsp_settings_filetype_json             = ['json-languageserver']
let g:lsp_settings_filetype_jsonc            = ['json-languageserver']
let g:lsp_settings_filetype_python           = ['pyright-langserver']
let g:lsp_settings_filetype_lua              = ['sumneko-lua-language-server']
let g:lsp_settings_filetype_java             = ['eclipse-jdt-ls']
let g:lsp_settings_filetype_vim              = ['vim-language-server']
let g:lsp_settings_filetype_sh               = ['bash-language-server']
let g:lsp_settings_filetype_bash             = ['bash-language-server']
let g:lsp_settings_filetype_markdown         = ['marksman']
let g:lsp_settings_filetype_ps1              = ['powershell-languageserver']
let g:lsp_settings_filetype_sql              = ['sql-language-server']
let g:lsp_settings_filetype_mysql            = ['sql-language-server']

function! VimenhancedOnLspBuffer() abort
  setlocal omnifunc=lsp#complete
  setlocal signcolumn=yes
  if exists('+tagfunc')
    setlocal tagfunc=lsp#tagfunc
  endif
  nmap <buffer> gd        <plug>(lsp-definition)
  nmap <buffer> K         <plug>(lsp-hover)
  nmap <buffer> gr        <plug>(lsp-references)
  nmap <buffer> gs        <plug>(lsp-document-symbol)
  nmap <buffer> gS        <plug>(lsp-workspace-symbol)
  nmap <buffer> <leader>rn <plug>(lsp-rename)
  nmap <buffer> <leader>ca <plug>(lsp-code-action)
  nmap <buffer> <leader>lf <plug>(lsp-document-format)
  nmap <buffer> [g        <plug>(lsp-previous-diagnostic)
  nmap <buffer> ]g        <plug>(lsp-next-diagnostic)
endfunction

augroup VimenhancedLsp
  autocmd!
  autocmd User lsp_buffer_enabled call VimenhancedOnLspBuffer()
  " vim-lsp is lazy-loaded: enable + attach the startup file explicitly
  autocmd VimEnter * if exists('*lsp#enable') | call lsp#enable() | call lsp#activate() | endif
augroup END

command! VimenhancedServers echo 'Extra servers: :LspInstallServer eclipse-jdt-ls | sumneko-lua-language-server | vim-language-server | bash-language-server | marksman | sql-language-server | powershell-languageserver | html-languageserver | css-languageserver'

function! VimenhancedEnableWebLsp() abort
  let g:lsp_settings_filetype_html = ['html-languageserver']
  let g:lsp_settings_filetype_css = ['css-languageserver']
  let g:lsp_settings_filetype_scss = ['css-languageserver']
  let g:lsp_settings_filetype_sass = ['css-languageserver']
  let g:lsp_settings_filetype_less = ['css-languageserver']
  if exists('*lsp#activate')
    call lsp#activate()
  endif
  echo 'Web LSP enabled for HTML/CSS/SCSS (install with :LspInstallServer html-languageserver / css-languageserver)'
endfunction

function! VimenhancedDisableWebLsp() abort
  let g:lsp_settings_filetype_html = []
  let g:lsp_settings_filetype_css = []
  let g:lsp_settings_filetype_scss = []
  let g:lsp_settings_filetype_sass = []
  let g:lsp_settings_filetype_less = []
  echo 'Web LSP disabled (fast omni/syntax mode)'
endfunction

command! EnableWebLsp call VimenhancedEnableWebLsp()
command! DisableWebLsp call VimenhancedDisableWebLsp()

" --- 11. ESLint + linters + fixers (ALE) ---
" ALE handles ESLint diagnostics and <leader>f auto-fix; vim-lsp handles
" gutter signs, completion, hover and navigation (no duplicate signs).
let g:ale_completion_enabled = 0
let g:ale_linters_explicit = 1
let g:ale_linters = {
      \ 'javascript': ['eslint'],
      \ 'javascriptreact': ['eslint'],
      \ 'typescript': ['eslint'],
      \ 'typescriptreact': ['eslint'],
      \ 'sh': ['shellcheck'],
      \ 'bash': ['shellcheck'],
      \ }
let g:ale_fixers = {
      \ 'javascript': ['prettier', 'eslint'],
      \ 'javascriptreact': ['prettier', 'eslint'],
      \ 'typescript': ['prettier', 'eslint'],
      \ 'typescriptreact': ['prettier', 'eslint'],
      \ 'html': ['prettier'],
      \ 'css': ['prettier'],
      \ 'scss': ['prettier'],
      \ 'less': ['prettier'],
      \ 'json': ['prettier'],
      \ 'jsonc': ['prettier'],
      \ 'markdown': ['prettier'],
      \ 'yaml': ['prettier'],
      \ 'python': ['ruff', 'black'],
      \ 'sql': ['sqlformat'],
      \ 'sh': ['shfmt'],
      \ 'bash': ['shfmt'],
      \ }
let g:ale_fix_on_save = 0
let g:ale_set_signs = 0
let g:ale_set_highlights = 1
let g:ale_virtualtext_cursor = 1
let g:ale_virtualtext_prefix = '  '
let g:ale_echo_msg_error_str = 'E'
let g:ale_echo_msg_warning_str = 'W'
let g:ale_echo_msg_format = '[%linter%] %s [%severity%]'
let g:ale_lint_on_text_changed = 'normal'
let g:ale_lint_on_insert_leave = 1
let g:ale_lint_delay = 250
" Use project-local ESLint first, then the user-local install from install.sh
let g:ale_javascript_eslint_executable = get(g:, 'ale_javascript_eslint_executable', expand('~/.local/bin/eslint'))
let g:ale_javascript_prettier_executable = get(g:, 'ale_javascript_prettier_executable', expand('~/.local/bin/prettier'))

function! VimenhancedFormat() abort
  " Prefer ALE fixers when configured for this filetype; fallback to LSP
  let l:fixers = get(g:ale_fixers, &filetype, [])
  if !empty(l:fixers)
    ALEFix
    return
  endif
  if exists(':LspDocumentFormatSync') == 2
    LspDocumentFormatSync
  elseif exists(':LspDocumentFormat') == 2
    LspDocumentFormat
  else
    echo 'No formatter configured for ' . &filetype
  endif
endfunction

nnoremap <silent> <leader>f :call VimenhancedFormat()<CR>
nmap <silent> <leader>en <plug>(ale_next_wrap)
nmap <silent> <leader>ep <plug>(ale_previous_wrap)
command! Format call VimenhancedFormat()
command! EslintFix ALEFix

" --- 12. Integrated terminal (native splits + optional floating) ---
" Native terminal works in Vim 9+ and Neovim even before :PlugInstall:
"   :VTerm [cmd] / :VsplitTerminal [cmd]  vertical split terminal
"   :HTerm [cmd] / :SplitTerminal [cmd]   horizontal split terminal
"   :Term [cmd]                           terminal in the current window
"   :TermToggle                           show/hide the last terminal
"   :TermClose                            kill and delete the last terminal
" With [cmd], ++shell runs it through the shell (pipes, env vars, etc.).
let g:vimenhanced_term_buf = -1
let g:vimenhanced_term_win = -1

function! VimenhancedTerminalSetup() abort
  setlocal nonumber norelativenumber nocursorline nofoldenable nospell
  setlocal signcolumn=no
  " In terminal-normal mode, q closes/hides the terminal (avoid accidental macro recording)
  if &filetype ==# 'floaterm'
    nnoremap <silent><buffer> q :FloatermHide<CR>
  else
    nnoremap <silent><buffer> q :TermToggle<CR>
  endif
  let g:vimenhanced_term_buf = bufnr('%')
  if exists('*win_getid')
    let g:vimenhanced_term_win = win_getid()
  endif
endfunction

function! VimenhancedOpenTerminal(layout, ...) abort
  if !has('terminal') && !has('nvim')
    echoerr 'This Vim was built without terminal support'
    return
  endif
  let l:cmd = get(a:000, 0, '')
  let l:flags = '++curwin'
  if !empty(l:cmd)
    " Keep command output visible after the process exits; run via shell.
    let l:flags .= ' ++noclose ++shell'
  elseif a:layout !=# 'current'
    " Interactive split terminal: close window automatically when shell exits.
    let l:flags .= ' ++close'
  endif
  if a:layout ==# 'vertical'
    vertical botright new
  elseif a:layout ==# 'horizontal'
    botright new
  endif
  if empty(l:cmd)
    execute 'terminal ' . l:flags
  else
    execute 'terminal ' . l:flags . ' ' . l:cmd
  endif
  if a:layout ==# 'horizontal'
    resize 15
  endif
  let b:vimenhanced_term_cmd = !empty(l:cmd)
  silent! file terminal
  call VimenhancedTerminalSetup()
  silent! startinsert
endfunction

function! VimenhancedTermToggle(...) abort
  let l:layout = get(a:000, 0, 'horizontal')
  if &buftype ==# 'terminal'
    if winnr('$') > 1
      close!
    else
      " Avoid E444 when terminal is the only window: leave buffer running, switch away
      silent! bprevious
      if &buftype ==# 'terminal'
        enew
      endif
    endif
    return
  endif
  let l:prev = exists('*win_getid') ? win_getid() : 0
  if g:vimenhanced_term_win > 0 && exists('*win_gotoid')
        \ && win_gotoid(g:vimenhanced_term_win) && &buftype ==# 'terminal'
    " close! hides the window while keeping the job alive
    close!
    return
  endif
  if l:prev > 0
    call win_gotoid(l:prev)
  endif
  if g:vimenhanced_term_buf > 0 && bufexists(g:vimenhanced_term_buf)
    if !VimenhancedTermAlive(g:vimenhanced_term_buf)
      silent! execute 'bwipeout! ' . g:vimenhanced_term_buf
      let g:vimenhanced_term_buf = -1
      let g:vimenhanced_term_win = -1
    else
      if l:layout ==# 'vertical'
        execute 'vertical sbuffer ' . g:vimenhanced_term_buf
      else
        execute 'botright sbuffer ' . g:vimenhanced_term_buf
        resize 15
      endif
      call VimenhancedTerminalSetup()
      silent! startinsert
      return
    endif
  endif
  call VimenhancedOpenTerminal(l:layout, '')
endfunction

function! VimenhancedTermAlive(buf) abort
  if a:buf <= 0 || !bufexists(a:buf)
    return 0
  endif
  if has('nvim')
    let l:chan = getbufvar(a:buf, '&channel', 0)
    if l:chan > 0
      try
        let l:info = nvim_get_chan_info(l:chan)
        return !empty(l:info)
      catch
        return 0
      endtry
    endif
    return 0
  endif
  if exists('*term_getstatus')
    return term_getstatus(a:buf) ==# 'running'
  endif
  return 1
endfunction

function! VimenhancedTermClose() abort
  let l:buf = &buftype ==# 'terminal' ? bufnr('%') : g:vimenhanced_term_buf
  if l:buf > 0 && bufexists(l:buf)
    execute 'bwipeout! ' . l:buf
  endif
  let g:vimenhanced_term_buf = -1
  let g:vimenhanced_term_win = -1
endfunction

augroup VimenhancedTerminalSetup
  autocmd!
  if has('nvim')
    autocmd TermOpen * call VimenhancedTerminalSetup()
    " Auto-close interactive (no-cmd) terminal windows when the shell exits.
    autocmd TermClose * if !get(b:, 'vimenhanced_term_cmd', 0) && winnr('$') > 1 | call timer_start(10, {-> execute('silent! close')}) | endif
  else
    autocmd TerminalOpen,TerminalWinOpen * call VimenhancedTerminalSetup()
  endif
  autocmd BufEnter * if &buftype ==# 'terminal' | call VimenhancedTerminalSetup() | endif
  autocmd BufWipeout * if bufnr('<abuf>') == g:vimenhanced_term_buf
        \ | let g:vimenhanced_term_buf = -1 | let g:vimenhanced_term_win = -1 | endif
augroup END

command! -nargs=* -complete=file VTerm          call VimenhancedOpenTerminal('vertical', <q-args>)
command! -nargs=* -complete=file VsplitTerminal call VimenhancedOpenTerminal('vertical', <q-args>)
command! -nargs=* -complete=file HTerm          call VimenhancedOpenTerminal('horizontal', <q-args>)
command! -nargs=* -complete=file SplitTerminal  call VimenhancedOpenTerminal('horizontal', <q-args>)
command! -nargs=* -complete=file Term           call VimenhancedOpenTerminal('current', <q-args>)
command! -nargs=? TermToggle call VimenhancedTermToggle(<f-args>)
command! TermClose  call VimenhancedTermClose()

" --- Run current file/project in terminal split ---
function! VimenhancedRun() abort
  write
  let l:file = expand('%:p')
  let l:ft = &filetype
  let l:cmd = ''
  if l:ft ==# 'python'
    let l:cmd = 'python3 ' . shellescape(l:file)
  elseif l:ft ==# 'javascript' || l:ft ==# 'javascriptreact'
    let l:cmd = 'node ' . shellescape(l:file)
  elseif l:ft ==# 'typescript' || l:ft ==# 'typescriptreact'
    if executable('tsx')
      let l:cmd = 'tsx ' . shellescape(l:file)
    else
      let l:cmd = 'npx tsx ' . shellescape(l:file)
    endif
  elseif l:ft ==# 'sh' || l:ft ==# 'bash'
    let l:cmd = 'bash ' . shellescape(l:file)
  elseif l:ft ==# 'ps1'
    let l:cmd = 'pwsh -File ' . shellescape(l:file)
  elseif l:ft ==# 'lua'
    let l:cmd = 'lua ' . shellescape(l:file)
  elseif l:ft ==# 'sql'
    if executable('psql') && !empty($DATABASE_URL)
      let l:cmd = 'psql "$DATABASE_URL" -f ' . shellescape(l:file)
    elseif executable('sqlite3')
      let l:cmd = 'sqlite3 < ' . shellescape(l:file)
    else
      let l:cmd = 'cat ' . shellescape(l:file) . '; echo ""; echo "Set DATABASE_URL or install sqlite3/psql to run SQL"'
    endif
  elseif l:ft ==# 'java'
    let l:cmd = 'javac ' . shellescape(l:file) . ' && java ' . shellescape(expand('%:t:r'))
  elseif l:ft ==# 'markdown'
    if executable('glow')
      let l:cmd = 'glow ' . shellescape(l:file)
    else
      let l:cmd = 'cat ' . shellescape(l:file)
    endif
  else
    echoerr 'No runner configured for filetype: ' . l:ft
    return
  endif
  call VimenhancedOpenTerminal('horizontal', l:cmd)
endfunction

command! Run call VimenhancedRun()
nnoremap <silent> <leader>R :Run<CR>

nnoremap <silent> <leader>ss :SessionSave<CR>
nnoremap <silent> <leader>sl :SessionLoad<CR>

" --- Sessions (save/restore splits + layout per project) ---
let s:session_dir = expand('~/.vim/sessions')
if has('win32') || has('win64')
  let s:session_dir = expand('~/vimfiles/sessions')
endif

function! VimenhancedSessionFile(...) abort
  let l:name = a:0 > 0 && !empty(a:1) ? a:1 : fnamemodify(getcwd(), ':t')
  let l:name = substitute(l:name, '[^A-Za-z0-9._-]', '_', 'g')
  return s:session_dir . '/' . l:name . '.vim'
endfunction

function! VimenhancedSessionSave(...) abort
  if !isdirectory(s:session_dir)
    call mkdir(s:session_dir, 'p')
  endif
  let l:file = VimenhancedSessionFile(get(a:000, 0, ''))
  execute 'silent! mksession! ' . fnameescape(l:file)
  echo 'Session saved: ' . l:file
endfunction

function! VimenhancedSessionLoad(...) abort
  let l:file = VimenhancedSessionFile(get(a:000, 0, ''))
  if !filereadable(l:file)
    echoerr 'No session: ' . l:file
    return
  endif
  execute 'silent! source ' . fnameescape(l:file)
  echo 'Session loaded: ' . l:file
endfunction

command! -nargs=? -complete=customlist,VimenhancedSessionComplete SessionSave call VimenhancedSessionSave(<q-args>)
command! -nargs=? -complete=customlist,VimenhancedSessionComplete SessionLoad call VimenhancedSessionLoad(<q-args>)
function! VimenhancedSessionComplete(arglead, cmdline, cursorpos) abort
  let l:files = globpath(s:session_dir, '*.vim', 0, 1)
  return filter(map(l:files, "fnamemodify(v:val, ':t:r')"), 'v:val =~? "^" . a:arglead')
endfunction

" Floating terminal (vim-floaterm, lazy-loaded on first use)
let g:floaterm_wintype   = 'float'
let g:floaterm_width     = 0.85
let g:floaterm_height    = 0.80
let g:floaterm_position  = 'center'
let g:floaterm_title     = 'vimenhanced terminal ($1/$2)'
let g:floaterm_autoclose = 'smart'
let g:floaterm_autoinsert = 'smart'
let g:floaterm_opener    = 'edit'
let g:floaterm_borderchars = ['─', '│', '─', '│', '╭', '╮', '╯', '╰']

nnoremap <silent> <leader>T :FloatermToggle<CR>
tnoremap <silent> <leader>T <C-\><C-n>:FloatermToggle<CR>
nnoremap <silent> <F7> :FloatermNew<CR>
tnoremap <silent> <F7> <C-\><C-n>:FloatermNew<CR>
nnoremap <silent> <F8> :FloatermNext<CR>
tnoremap <silent> <F8> <C-\><C-n>:FloatermNext<CR>
nnoremap <silent> <F9> :FloatermPrev<CR>
tnoremap <silent> <F9> <C-\><C-n>:FloatermPrev<CR>
nnoremap <silent> <leader>vx :FloatermKill<CR>

" Native terminal mappings (available without any plugin)
nnoremap <silent> <leader>tt :TermToggle horizontal<CR>
nnoremap <silent> <leader>tv :TermToggle vertical<CR>
nnoremap <silent> <leader>tc :TermClose<CR>
nnoremap <silent> <leader>vt :VTerm<CR>
nnoremap <silent> <leader>vs :VTerm<CR>
nnoremap <silent> <leader>ht :HTerm<CR>
nnoremap <silent> <leader>ts :HTerm<CR>
tnoremap <silent> <Esc> <C-\><C-n>
tnoremap <silent> <C-q> <C-\><C-n>:TermToggle<CR>

" --- 13. Split / vsplit by command ---
" Fast split navigation (normal + terminal)
nnoremap <silent> <C-h> <C-w>h
nnoremap <silent> <C-j> <C-w>j
nnoremap <silent> <C-k> <C-w>k
nnoremap <silent> <C-l> <C-w>l
tnoremap <silent> <C-h> <C-\><C-n><C-w>h
tnoremap <silent> <C-j> <C-\><C-n><C-w>j
tnoremap <silent> <C-k> <C-\><C-n><C-w>k
tnoremap <silent> <C-l> <C-\><C-n><C-w>l
" Resize splits
nnoremap <silent> <M-h> <C-w>5<
nnoremap <silent> <M-l> <C-w>5>
nnoremap <silent> <M-k> <C-w>2+
nnoremap <silent> <M-j> <C-w>2-

" :Vsplit [file] / :Split [file]  split current buffer or open [file]
" :VsplitNew / :SplitNew          split with a new empty buffer
" Native :split / :vsplit also work (splitright/splitbelow are enabled).
function! VimenhancedVsplit(...) abort
  if a:0 > 0 && !empty(a:1)
    execute 'vsplit ' . a:1
  else
    vsplit
  endif
endfunction

function! VimenhancedSplit(...) abort
  if a:0 > 0 && !empty(a:1)
    execute 'split ' . a:1
  else
    split
  endif
endfunction

function! VimenhancedVsplitNew() abort
  vsplit
  enew
endfunction

function! VimenhancedSplitNew() abort
  split
  enew
endfunction

command! -nargs=? -complete=file Vsplit     call VimenhancedVsplit(<f-args>)
command! -nargs=? -complete=file Split      call VimenhancedSplit(<f-args>)
command! VsplitNew call VimenhancedVsplitNew()
command! SplitNew  call VimenhancedSplitNew()

nnoremap <silent> <leader>sv :Vsplit<CR>
nnoremap <silent> <leader>sh :Split<CR>
nnoremap <silent> <leader>vn :VsplitNew<CR>
nnoremap <silent> <leader>hn :SplitNew<CR>
nnoremap <silent> <leader>sc :close<CR>
nnoremap <silent> <leader>so :only<CR>
nnoremap <silent> <leader>sw <C-w>w
nnoremap <silent> <leader>s= <C-w>=
nnoremap <silent> <leader>s> <C-w>5>
nnoremap <silent> <leader>s< <C-w>5<
nnoremap <silent> <leader>s+ <C-w>5+
nnoremap <silent> <leader>s- <C-w>5-
