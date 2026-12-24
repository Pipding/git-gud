#!/usr/bin/env bash
set -e

INSTALL_DIR="${GIT_GUD_DIR:-$HOME/.local/share/git-gud}"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/commands"

if ! command -v git >/dev/null 2>&1; then
    echo "Git doesn't appear to be available. Is it installed and in your PATH?"
    exit 1
fi

echo "Removing git aliases"
for f in "$SRC_DIR"/*; do
    name=$(basename "$f")
    git config --global --unset "alias.$name" || true
    echo "Removed git $name"
done

echo "Purging install directory"
rm -rf "$INSTALL_DIR"

echo "Uninstall complete"
