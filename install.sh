#!/usr/bin/env bash
# Symlink the scripts into ~/.local/bin.
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)/bin"
mkdir -p "$HOME/.local/bin"
for f in "$src"/*; do
  ln -sfn "$f" "$HOME/.local/bin/$(basename "$f")"
  echo "linked $(basename "$f")"
done
