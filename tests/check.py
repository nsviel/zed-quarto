#!/usr/bin/env python3
"""Check the Quarto 2 parser and the Zed queries on the qualification fixture."""

import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / "tests" / "qualification.qmd"


def check(grammar, work):
    config = work / "config.json"
    config.write_text("{}")
    cli = os.environ.get("TREE_SITTER", "tree-sitter")

    def tree_sitter(command, *args):
        return subprocess.check_output(
            [cli, command, "--config-path", str(config), *args, str(FIXTURE)],
            cwd=grammar,
            text=True,
            env={**os.environ, "XDG_CACHE_HOME": str(work / "cache"), "NO_COLOR": "1"},
        )

    tree = tree_sitter("parse", "--cst")
    if len(re.findall(r"\bpandoc_div\s*$", tree, re.MULTILINE)) != 4:
        raise AssertionError("Expected nested columns containing two fragments")
    for node in ("pandoc_span", "shortcode", "pandoc_math", "pandoc_display_math"):
        if not re.search(rf"\b{node}\s*$", tree, re.MULTILINE):
            raise AssertionError(f"Missing official node {node}")

    queries = ROOT / "languages" / "quarto"
    highlights = tree_sitter("query", "--captures", str(queries / "highlights.scm"))
    for capture, sample in (
        ("tag", "Premier fragment"),
        ("function", "meta"),
        ("attribute", ".confetti"),
        ("property", "filename"),
    ):
        if not re.search(rf" - {capture}, [^\n]* text: `{re.escape(sample)}`", highlights):
            raise AssertionError(f"Missing highlight {capture} for {sample}")

    injections = tree_sitter("query", str(queries / "injections.scm"))
    for marker, start in (
        (None, 'title: "Qualification Quarto 2"'),
        ("wgsl", "@compute @workgroup_size(1)\nfn simple_shader() {}"),
        (".wgsl", "@compute @workgroup_size(1)\nfn attributed_shader() {}"),
        (".python", 'def first():\n    return "one"'),
        ("python", '#| echo: false\n#| label: cell-example\nprint("two")'),
        ("=html", '<span class="sample">HTML brut</span>'),
        ("<html", "<strong>Lecteur HTML</strong>"),
        ("=html", '<span class="sample">HTML inline</span>'),
        (None, "$\\alpha + x^2$"),
        (None, "$$\n\\frac{a}{b}\n$$"),
    ):
        source = FIXTURE.read_bytes()
        before = source[:source.index(start.encode())]
        row = before.count(b"\n")
        column = len(before.rsplit(b"\n", 1)[-1])
        location = f"injection.content, start: ({row}, {column})"
        if not any(
            (not marker or f"text: `{marker}`" in match) and location in match
            for match in injections.split("  pattern:")
        ):
            raise AssertionError(f"Missing injection for {marker or start}")
    outline = tree_sitter("query", "--captures", str(queries / "outline.scm"))
    names = re.findall(r" - name, [^\n]* text: `([^`]+)`", outline)
    if names != ["<!-- BLOC: Présentation -->"]:
        raise AssertionError(f"Unexpected outline entries {names}")
    print("Quarto 2 structure, highlights, injections and outline verified.")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(f"Usage: {sys.argv[0]} Q2_TREE_SITTER_QMD_DIR")
    with tempfile.TemporaryDirectory(prefix="quarto-zed-test-") as directory:
        check(Path(sys.argv[1]).resolve(), Path(directory))
