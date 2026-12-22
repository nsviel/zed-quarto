#!/bin/sh
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Usage: $0 WASI_SDK_DIR [Q2_SOURCE_ARCHIVE]" >&2
    exit 2
fi

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
clang=$1/bin/clang
expected_archive=de2adebd79f46228412508310ffadea396754e2ea3e610958a8a215566a4ffa1
revision=$(sed -n 's/^rev = "\(.*\)"$/\1/p' "$root/extension.toml")
git_path=$(sed -n 's/^path = "\(.*\)"$/\1/p' "$root/extension.toml")
tag=v2.0.54

build=$(mktemp -d)
trap 'rm -rf -- "$build"' EXIT
trap 'exit 1' HUP INT TERM
if [ "$#" -eq 2 ]; then
    archive=$2
else
    archive=$build/q2.tar.gz
    curl -fLsS "https://codeload.github.com/quarto-dev/q2/tar.gz/refs/tags/$tag" -o "$archive"
fi

printf '%s  %s\n' "$expected_archive" "$archive" | sha256sum --check
archive_root=q2-${tag#v}
tar -xzf "$archive" -C "$build" "$archive_root/$git_path/src"

# Quarto names its parser markdown, as does Zed's bundled Markdown parser.
# Compile the unchanged sources with a distinct entry-point symbol.
src=$build/$archive_root/$git_path/src
"$clang" -fPIC -shared -Os -ffile-prefix-map="$build"=. -Dtree_sitter_markdown=tree_sitter_quarto \
    -Wl,--export=tree_sitter_quarto -I "$src" "$src/parser.c" "$src/scanner.c" \
    -o "$build/quarto.wasm"
install -m 644 "$build/quarto.wasm" "$root/grammars/quarto.wasm"
printf 'Built Quarto grammar from %s (%s)\n' "$tag" "$revision"
sha256sum "$root/grammars/quarto.wasm"
