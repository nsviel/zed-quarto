# Quarto 2 pour Zed

Colorisation de `.qmd` à partir de la grammaire officielle de Quarto 2, injections de langages et plan par commentaires `<!-- BLOC: … -->`.

Sous Linux, installer le WASM fourni avec `scripts/install.sh`. Le bouton **Install Dev Extension** tente de recompiler la grammaire et échoue avec `symbol exported via --export not found: tree_sitter_quarto`. Le script installe directement le binaire préparé pour Zed.

Depuis ce dépôt, pour essayer l’extension dans un profil isolé.

```sh
profile=$(mktemp -d)
./scripts/install.sh "$profile"
zed --user-data-dir "$profile" tests/qualification.qmd
```

Pour un profil existant, quitter Zed, déplacer toute ancienne extension `quarto` hors de son dossier `extensions/installed/`, puis passer le dossier de données du profil au script. Le chemin par défaut sous Linux est `${XDG_DATA_HOME:-$HOME/.local/share}/zed`. Les couleurs HTML, LaTeX et WGSL utilisent respectivement les extensions Zed HTML, LaTeX et WGSL/WESL si elles sont installées dans ce profil.

Voir la [documentation](docs/README.md) pour la reconstruction du WASM et la qualification.

L’extension est distribuée sous [licence MIT](LICENSE). Voir les [attributions](NOTICE.md) pour le parseur et les composants tiers.
