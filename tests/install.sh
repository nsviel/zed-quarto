#!/bin/sh
# Installation into an empty account: first run, rerun, independence from the sources, update, failure.
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "${tmp:?}"' EXIT
export HOME=$tmp/home XDG_DATA_HOME=$tmp/data
mkdir "$HOME" "$tmp/src"
fail() { echo "FAIL: $1" >&2; exit 1; }
cp -R "$repo/install" "$repo/extension.toml" "$repo/LICENSE" "$repo/NOTICE.md" "$repo/languages" "$repo/grammars" "$tmp/src/"
target=$XDG_DATA_HOME/zed/extensions/installed/nsviel-quarto2
app=$XDG_DATA_HOME/quarto-zed

! "$tmp/src/install" --check || fail 'check passes before install'
"$tmp/src/install" >/dev/null || fail 'first install'
[ -s "$target/grammars/quarto.wasm" ] && [ ! -L "$target" ] || fail 'extension content'
before=$(find "$tmp/data" -printf '%p %T@\n' | sort)
"$tmp/src/install" >/dev/null && [ "$(find "$tmp/data" -printf '%p %T@\n' | sort)" = "$before" ] || fail 'rerun changed files'
mv "$tmp/src" "$tmp/moved"
"$app/current/install" --check || fail 'check without the sources'
echo '# edited' >> "$target/extension.toml"
! "$app/current/install" --check || fail 'altered extension not detected'
"$app/current/install" >/dev/null && "$app/current/install" --check || fail 'repair from the installed version'
good=$(readlink "$app/current")
rm "$tmp/moved/grammars/quarto.wasm"
! "$tmp/moved/install" >/dev/null 2>&1 || fail 'incomplete sources installed'
[ "$(readlink "$app/current")" = "$good" ] && "$app/current/install" --check || fail 'failure changed the installation'
[ "$(ls "$XDG_DATA_HOME/zed/extensions")" = installed ] || fail 'staging left behind'
echo 'install: ok'
