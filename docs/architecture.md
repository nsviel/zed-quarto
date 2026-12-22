# Architecture de l’extension

Le langage `Quarto` est associé à `.qmd` par [config.toml](../languages/quarto/config.toml). Il utilise la grammaire unifiée de Quarto 2.0.54, qui analyse les blocs et les inlines dans un seul arbre. Les extensions de rendu Quarto peuvent fournir leurs propres filtres et styles. Les contrôles sémantiques et le rendu sont effectués par le CLI `q2`.

```mermaid
flowchart LR
  QMD["Source .qmd"] --> Zed["Zed · Quarto"]
  Zed --> Grammar["Tree-sitter officiel · Quarto 2"]
  Grammar --> Queries["Captures Zed · plan et couleurs"]
  Grammar --> Injection["Plages injectées"]
  Injection --> Target["Grammaires des langages cibles"]
  Queries --> Theme["Thème Zed"]
  Target --> Theme
  QMD --> Q2["q2 · diagnostics et rendu"]
```

| Emplacement | Responsabilité |
| --- | --- |
| [extension.toml](../extension.toml) | Identifiant du paquet Zed et révision Quarto officielle. L’extension est déclarative. |
| [grammars/quarto.wasm](../grammars/quarto.wasm) | Sources officielles compilées avec l’ABI 15. Le nom de la fonction d’entrée est isolé à la compilation pour éviter une collision avec la grammaire Markdown intégrée à Zed. Le scanner et les tables du parseur sont ceux de Quarto. |
| [highlights.scm](../languages/quarto/highlights.scm) | Captures adaptées aux thèmes Zed, avec des règles sur les nœuds sémantiques d’attribut, de span, de shortcode et de citation. Les blocs de code restent disponibles pour la grammaire injectée. |
| [injections.scm](../languages/quarto/injections.scm) | Le front matter délègue à YAML. Les blocs statiques utilisent l’info string ou la première classe d’attribut. Chaque fence injecte son corps en une plage. Les cellules utilisent leur identifiant ou un alias ciblé pour OJS et lmd. HTML et LaTeX couvrent les constructions brutes et les lecteurs correspondants, et LaTeX reçoit la formule avec ses délimiteurs. |
| [outline.scm](../languages/quarto/outline.scm) | Le plan capture les commentaires `<!-- BLOC: … -->` avec leur texte complet. Il dépend d’un nœud officiel `comment`. |
| [tests](../tests) | Exemple Reveal.js reproductible et assertions sur l’arbre et les captures. |

Le manifeste épingle [le commit Quarto 2 `5a9c7e5`](https://github.com/quarto-dev/q2/tree/5a9c7e5751375b82b311d3eb14a552c54647c520/crates/tree-sitter-qmd). La seule adaptation est le symbole d’entrée WASM `tree_sitter_quarto`. Le pilote de compilation et l’installation du binaire précompilé sont documentés dans le [protocole](development/zed.md). Les extensions de langages cibles restent indépendantes de ce dépôt.

Une requête doit correspondre aux nœuds du pin déclaré et utiliser des captures disponibles dans les thèmes Zed. Vérifier les bornes sur un cas imbriqué et sur des blocs successifs avant de modifier une injection. Traiter les constructions pédagogiques à partir de leurs divs, spans, shortcodes ou commentaires ordinaires. Dans une cellule, les lignes `#|` appartiennent au corps fourni par la grammaire officielle et reçoivent la coloration de commentaires du langage injecté. Le découpage YAML des options n’est pas exposé par cet arbre.
