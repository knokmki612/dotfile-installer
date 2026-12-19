#!/bin/sh
set -eu

tmp=$(mktemp -d)
export HOME="$tmp/home"
repo="$tmp/dotfiles"
mkdir -p "$HOME" "$repo/config" "$repo/editor" "$repo/tools"
touch "$repo/config/keep" "$repo/config/local" "$repo/setup.json" "$repo/setupXjson"
printf 'path = editor\npath = tools\n' >"$repo/.gitmodules"
printf 'setup.json\n\neditor\n' >"$repo/.dotfileignore"

sh install.sh "$repo"
test ! -L "$HOME/..dotfileignore"
test ! -L "$HOME/.setup.json"
test ! -L "$HOME/.editor"
test -L "$HOME/.setupXjson"
test -L "$HOME/.tools"
test -L "$HOME/.config/keep"

export HOME="$tmp/other"
mkdir "$HOME"
printf 'config/local\n' >"$HOME/.dotfileignore"
echo local >"$HOME/.conflict"
echo shared >"$repo/conflict"
printf 'n\n' | sh install.sh "$repo"
test ! -L "$HOME/.config/local"
test ! -L "$HOME/.setup.json"
test -L "$HOME/.config/keep"
grep -qx conflict "$HOME/.dotfileignore"
! grep -qx conflict "$repo/.dotfileignore"
