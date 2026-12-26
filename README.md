# Quarto for Zed

Syntax highlighting for `.qmd` files in Zed, using the Quarto 2 grammar bundled with the extension. The outline includes slide blocks marked with `<!-- BLOC: … -->`. Language injections use the corresponding grammars available in your Zed profile.

On Linux, download `quarto-zed.tar.gz` from the [latest stable release](https://github.com/nsviel/quarto-zed/releases/latest).

```sh
tar -xzf quarto-zed.tar.gz
cd quarto-zed
./install
```

Restart Zed and open a `.qmd` file. Run `./install --check` from the extracted archive to verify the installed version. If you have an older Quarto extension installed under the ID `quarto`, follow the [migration instructions](#migrate-from-the-old-extension-id) before installing.

See the [development documentation](docs/development/zed.md) for grammar builds and qualification, and the [notices](NOTICE.md) for upstream attributions. The extension is distributed under the [MIT license](LICENSE).

## Migrate from the old extension ID

Quit Zed and move the extension installed as `quarto` out of `extensions/installed/` before running the installer. Both packages register the Quarto language for `.qmd` files. The new package ID is `nsviel-quarto2`.

## Development on `main`

The release archive includes the compiled WASM and uses a retained copy under `$XDG_DATA_HOME/quarto-zed` (default `~/.local/share/quarto-zed`). Zed reads its extensions under `${XDG_DATA_HOME:-$HOME/.local/share}/zed`. For development from a checkout, use the same installer in an isolated profile.

```sh
profile=$(mktemp -d)
XDG_DATA_HOME=$profile/data ./install
zed --user-data-dir "$profile/data/zed" tests/qualification.qmd
```

Zed's **Install Dev Extension** rebuild path currently fails with `symbol exported via --export not found: tree_sitter_quarto`. Use the bundled WASM or the documented [grammar build](docs/development/zed.md).

## Publishing

Machines use the latest stable GitHub release. The release script requires authenticated `gh`, a clean `main` synchronized with `origin/main`, and a fresh tag matching `extension.toml`. It runs `tests/install.sh` and creates `dist/quarto-zed.tar.gz`.

```sh
scripts/release.sh vX.Y.Z
```

Use `--notes` or `--notes-file` for custom notes. Publish a higher version for corrections. The archive has a `quarto-zed/` root with `install`. Installations are activated via `current` and verified with `install --check`.
