# Quarto 2 pour Zed

Colorisation de `.qmd` à partir de la grammaire officielle de Quarto 2, injections de langages et plan par commentaires `<!-- BLOC: … -->`.

Sous Linux, `./install` installe le WASM fourni et les requêtes dans Zed, depuis une copie gardée sous `$XDG_DATA_HOME/quarto-zed` : les sources peuvent ensuite être supprimées. `./install --check` le vérifie sans rien écrire. Le bouton **Install Dev Extension** tente de recompiler la grammaire et échoue avec `symbol exported via --export not found: tree_sitter_quarto`.

Depuis ce dépôt, pour essayer l’extension dans un profil isolé.

```sh
profile=$(mktemp -d)
XDG_DATA_HOME=$profile/data ./install
zed --user-data-dir "$profile/data/zed" tests/qualification.qmd
```

L’identifiant du paquet est `nsviel-quarto2`. Pour migrer un profil qui utilise encore une extension installée sous `quarto`, quitter Zed et déplacer cette ancienne extension hors de `extensions/installed/` avant de lancer le script. Les deux paquets déclarent le langage Quarto pour les fichiers `.qmd`. Zed est lu sous `${XDG_DATA_HOME:-$HOME/.local/share}/zed`. Les couleurs HTML, LaTeX et WGSL utilisent respectivement les extensions Zed HTML, LaTeX et WGSL/WESL si elles sont installées dans ce profil.

Voir la [documentation](docs/README.md) pour la reconstruction du WASM et la qualification.

L’extension est distribuée sous [licence MIT](LICENSE). Voir les [attributions](NOTICE.md) pour le parseur et les composants tiers.

## Publier une version

Une release GitHub stable (ni brouillon ni préversion) est la seule chose que les machines consomment : les dotfiles
installent la dernière publiée. Elle porte l’archive `quarto-zed.tar.gz` produite par `scripts/package.sh` depuis le commit
publié, à attacher sous ce nom exact.

```sh
scripts/package.sh
gh release create vX.Y.Z dist/quarto-zed.tar.gz --title vX.Y.Z    # ou par l’interface web de GitHub
```

Contrat de l’archive : un dossier `quarto-zed/` contenant `install` (copie tout sous `$XDG_DATA_HOME/quarto-zed/` et bascule
`current`, sans dépendre des sources), `install --check` (lecture seule) et, au besoin, `packages.arch`.
