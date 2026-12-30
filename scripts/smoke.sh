#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VIMRC="$ROOT/.vimrc"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

command -v vim >/dev/null 2>&1 || fail "vim not found"

# 1) Config loads cleanly
vim -Nu "$VIMRC" -n -es +qa >/dev/null 2>"$TMP/err.txt" || fail "vim failed to load .vimrc"
pass "vim loads .vimrc"

# 2) Core options
vim -Nu "$VIMRC" -n -es +"redir! > $TMP/out.txt | silent echo &number . ' ' . &relativenumber . ' ' . &hidden . ' ' . &splitright . ' ' . &splitbelow | redir END | qa" >/dev/null 2>&1
grep -q "1 0 1 1 1" "$TMP/out.txt" && pass "core options set" || fail "core options unexpected: $(cat "$TMP/out.txt")"

# 3) Key mappings exist
vim -Nu "$VIMRC" -n -es +"redir! > $TMP/maps.txt | silent echo maparg('<C-h>','n') | silent echo maparg('<leader>sv','n') | silent echo maparg('<leader>tt','n') | silent echo maparg('<leader>R','n') | silent echo maparg('<leader>f','n') | redir END | qa" >/dev/null 2>&1
grep -q "<C-W>h" "$TMP/maps.txt" && pass "split navigation mapping" || fail "missing split navigation mapping"
grep -q ":Vsplit<CR>" "$TMP/maps.txt" && pass "vsplit mapping" || fail "missing vsplit mapping"
grep -q ":TermToggle horizontal<CR>" "$TMP/maps.txt" && pass "terminal toggle mapping" || fail "missing terminal mapping"
grep -q ":Run<CR>" "$TMP/maps.txt" && pass "run mapping" || fail "missing run mapping"

# 4) Commands exist
vim -Nu "$VIMRC" -n -es +"redir! > $TMP/cmds.txt | silent echo exists(':Vsplit') . ' ' . exists(':Split') . ' ' . exists(':TermToggle') . ' ' . exists(':Format') . ' ' . exists(':Run') . ' ' . exists(':SessionSave') . ' ' . exists(':FileTree') | redir END | qa" >/dev/null 2>&1
grep -q "2 2 2 2 2 2 2" "$TMP/cmds.txt" && pass "core commands exist" || fail "missing commands: $(cat "$TMP/cmds.txt")"

# 5) Leader is Space
vim -Nu "$VIMRC" -n -es +"call writefile([get(g:,'mapleader','NONE')], '$TMP/leader.txt') | qa" >/dev/null 2>&1
if [ "$(wc -c < "$TMP/leader.txt" | tr -d ' ')" = "2" ]; then
  pass "leader is Space"
else
  fail "leader unexpected (bytes $(wc -c < "$TMP/leader.txt"))"
fi

echo "All smoke checks passed."
