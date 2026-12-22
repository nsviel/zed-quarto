# Attributions et licences

- L’extension Quarto pour Zed est sous [licence MIT](LICENSE). Elle reprend du travail de Chris Kennedy dans [ck37/zed-quarto-extension](https://github.com/ck37/zed-quarto-extension).
- `grammars/quarto.wasm` est compilé depuis la grammaire officielle de [Quarto 2.0.54](https://github.com/quarto-dev/q2/tree/5a9c7e5751375b82b311d3eb14a552c54647c520/crates/tree-sitter-qmd), © 2025–2026 Posit, PBC. La grammaire dérive de [tree-sitter-markdown](https://github.com/MDeiml/tree-sitter-markdown), © 2021 Matthias Deiml. Les notices MIT de [Quarto 2](grammars/LICENSE-posit) et du [composant Tree-sitter](grammars/LICENSE-quarto) accompagnent le WASM. Le [script de construction](scripts/build-grammar.sh) indique comment reproduire le binaire et le nom de son point d’entrée pour Zed.
- Les grammaires des langages injectés (dont HTML, LaTeX et WGSL) sont fournies par Zed ou par leurs extensions respectives. Le paquet n’en distribue aucun binaire.
