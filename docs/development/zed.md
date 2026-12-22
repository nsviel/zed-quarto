# Développement et qualification dans Zed

## Installer et reconstruire

L’[installation](../../README.md) copie un paquet autonome dans le dossier `extensions/installed` du profil choisi. Le script s’arrête si l’identifiant est déjà présent. Zed charge les grammaires déclarées depuis les WASM installés. Le flux de compilation « Install Dev Extension » associe automatiquement le nom Zed `quarto` à un export `tree_sitter_quarto`, tandis que les sources officielles exportent `tree_sitter_markdown`. Utiliser le paquet et le script de cette extension, qui compilent explicitement le nom d’entrée attendu. [Code du constructeur Zed](https://github.com/zed-industries/zed/blob/3b41dc26161f439597e42a189131869c46775d8c/crates/extension/src/extension_builder.rs)

Le binaire livré est indépendant de l’architecture de la machine hôte. Sa reconstruction a été qualifiée sous Linux avec WASI SDK 34.0.

```sh
./scripts/build-grammar.sh /chemin/vers/wasi-sdk-34.0
```

Passer l’archive source GitHub du tag `v2.0.54` en deuxième argument pour reconstruire hors ligne. Le script vérifie son SHA-256 avant extraction. Deux constructions dans des répertoires temporaires distincts ont produit la même empreinte.

```text
f83dec99e1be7de287f735e0e30faf96d2be42511fca8df1e2c7eb5452a9cf2c  grammars/quarto.wasm
```

Lors d’une montée de version, mettre à jour le tag et l’empreinte de l’archive dans le script, le SHA et le chemin dans le manifeste, la licence si elle évolue et les captures affectées. Consigner le compilateur et la nouvelle empreinte du WASM.

## Vérifier l’arbre, les requêtes et le rendu

Depuis le dépôt de l’extension, fournir au test le dossier `crates/tree-sitter-qmd` du tag officiel. Le script utilise Tree-sitter CLI 0.25.10 avec un cache isolé. La variable `TREE_SITTER` permet d’indiquer un exécutable hors du `PATH`.

```sh
python3 tests/check.py /chemin/vers/q2/crates/tree-sitter-qmd
```

Pour le rendu, copier `tests/qualification.qmd` dans un dossier temporaire, exécuter `q2 render qualification.qmd --to revealjs --no-execute` et vérifier la présence des colonnes et des deux fragments dans le HTML. La fixture comprend un span initial, un shortcode, un commentaire de cours, des métadonnées YAML et des fences de formes différentes. Le rendu de référence utilise uniquement la syntaxe prise en charge par Quarto 2.

Dans un profil Zed propre, ouvrir la fixture, vérifier que le mode est Quarto, puis installer les extensions HTML, LaTeX et WGSL/WESL et rouvrir le fichier. Vérifier les couleurs de l’attribut `.fragment`, le nom du shortcode, les valeurs YAML, les deux fences WGSL, l’équation, le HTML brut, le lecteur HTML, le HTML inline et la cellule Python. Tester le plan avec et sans commentaire `BLOC:` et vérifier qu’un fence inachevé retrouve sa structure après fermeture. Vérifier aussi qu’un fichier `.md` du même profil continue à utiliser Markdown.
