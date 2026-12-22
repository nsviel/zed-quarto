#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 ZED_USER_DATA_DIR" >&2
    exit 2
fi

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
extensions=$1/extensions
target=$extensions/installed/quarto

if [ -e "$target" ] || [ -L "$target" ]; then
    echo "An extension already exists at $target. Move it aside before installing." >&2
    exit 1
fi

if [ ! -s "$root/grammars/quarto.wasm" ]; then
    echo "Missing grammars/quarto.wasm. Restore the bundled file or run scripts/build-grammar.sh." >&2
    exit 1
fi

mkdir -p "$extensions/installed"
staging=$(mktemp -d "$extensions/quarto.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "$staging/grammars"
cp "$root/grammars/quarto.wasm" "$root/grammars/LICENSE-quarto" \
    "$root/grammars/LICENSE-posit" "$staging/grammars/"
cp -R "$root/extension.toml" "$root/LICENSE" "$root/NOTICE.md" "$root/languages" "$staging/"
mv -T -n -- "$staging" "$target"
if [ -d "$staging" ]; then
    echo "An extension already exists at $target." >&2
    exit 1
fi
printf 'Installed Quarto in %s\n' "$target"
