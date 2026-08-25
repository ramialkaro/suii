#!/usr/bin/env python3
"""Regenerates the celebrant figure from `figure.js`, the single source.

The figure has to exist in three places — the Flutter painter, the
landing page and the Figma file — and the one thing that must never
happen is the three drifting apart. So the shapes are authored once in
`figure.js` (open `preview.html` or `sizes.html` next to it to iterate
visually) and this script rewrites the derived files.

    python3 tool/figure/sync_figure.py [--landing ../suii-landing-page]

Writes:
  lib/widgets/figure_parts.dart          the Flutter painter's geometry
  <landing>/src/celebrant.js             the site's mirror, if the path exists
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
APP_ROOT = HERE.parent.parent

DART_HEADER = """// GENERATED — do not edit by hand.
//
// The figure geometry is shared with the landing page and the Figma file.
// Change the shapes in tool/figure/figure.js, iterate against
// tool/figure/preview.html, then run:
//
//     python3 tool/figure/sync_figure.py
//
// A stylized but anatomically proportioned athlete on a 240 x 400 grid:
// 7.5 heads tall, standing in the celebration pose. Deliberately not a
// likeness of any real person — no face, no crest, no number and no
// distinctive hairstyle. See docs/LIKENESS.md.

/// One painted shape: the palette slot that fills it, what it is, and its
/// SVG path data.
typedef FigurePart = ({String token, String name, String path});

const figureGridWidth = 240.0;
const figureGridHeight = 400.0;

/// Painted in order, so limbs land behind the kit and the core shadow
/// lands on top of everything.
const figureParts = <FigurePart>[
"""

JS_HEADER = """// GENERATED — do not edit by hand.
//
// Mirrored from the Suii app repo, which owns the figure:
// https://github.com/ramialkaro/suii — tool/figure/figure.js
// Change it there, run tool/figure/sync_figure.py, and copy the result
// across so the site and the app can never disagree about the figure.
//
// A stylized athlete on a 240 x 400 grid, 7.5 heads tall, in the
// celebration pose. Not a likeness of any real person.

export const FIGURE_GRID = { width: 240, height: 400 }

export const FIGURE_PARTS = [
"""


def read_source() -> tuple[list[tuple[str, str, str]], dict[str, dict[str, str]]]:
    src = (HERE / "figure.js").read_text()

    parts = re.findall(r"\['(\w+)', '([\w-]+)', '([^']+)'\]", src)
    if not parts:
        raise SystemExit("no parts found in figure.js — did the format change?")

    block = re.search(r"export const PALETTES = \{(.*?)\n\}", src, re.S)
    if not block:
        raise SystemExit("no PALETTES block found in figure.js")

    palettes: dict[str, dict[str, str]] = {}
    for line in block.group(1).strip().splitlines():
        row = re.match(r"\s*(\w+):\s*\{(.*)\},?\s*$", line)
        if row:
            palettes[row.group(1)] = dict(re.findall(r"(\w+): '([^']+)'", row.group(2)))

    tokens = {token for token, _, _ in parts}
    for name, palette in palettes.items():
        missing = tokens - set(palette)
        if missing:
            raise SystemExit(f"palette {name!r} is missing slots: {sorted(missing)}")

    return parts, palettes


def write_dart(parts) -> Path:
    rows = "\n".join(
        f"  (token: '{token}', name: '{name}', path: '{d}')," for token, name, d in parts
    )
    out = APP_ROOT / "lib" / "widgets" / "figure_parts.dart"
    out.write_text(DART_HEADER + rows + "\n];\n")
    return out


def write_js(parts, palettes, landing: Path) -> Path | None:
    target = landing / "src" / "celebrant.js"
    if not target.parent.is_dir():
        return None

    rows = "\n".join(f"  ['{token}', '{name}', '{d}']," for token, name, d in parts)
    palette_rows = "\n".join(
        "  {}: {{ {} }},".format(name, ", ".join(f"{k}: '{v}'" for k, v in palette.items()))
        for name, palette in palettes.items()
    )
    body = "\n".join([
        JS_HEADER + rows,
        "]",
        "",
        "export const KIT_PALETTES = {",
        palette_rows,
        "}",
        "",
        "// The figure as an SVG fragment, ready to drop inside an <svg> element.",
        "export const celebrantParts = (kit = 'home') => {",
        "  const palette = KIT_PALETTES[kit] ?? KIT_PALETTES.home",
        "  return FIGURE_PARTS",
        "    .map(([token, name, d]) => `<path class=\"${name}\" fill=\"${palette[token]}\" d=\"${d}\"/>`)",
        "    .join('')",
        "}",
        "",
        "// A complete, self-contained <svg> element.",
        "export const celebrantSVG = (kit = 'home') =>",
        "  `<svg viewBox=\"0 0 ${FIGURE_GRID.width} ${FIGURE_GRID.height}\" aria-hidden=\"true\" focusable=\"false\">${celebrantParts(kit)}</svg>`",
        "",
    ])
    target.write_text(body)
    return target


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--landing",
        default=str(APP_ROOT.parent / "suii-landing-page"),
        help="path to the landing-page checkout (skipped if it is not there)",
    )
    args = parser.parse_args()

    parts, palettes = read_source()
    written = [write_dart(parts)]
    js = write_js(parts, palettes, Path(args.landing).expanduser().resolve())
    if js:
        written.append(js)

    # Handy for pasting into a use_figma script.
    (HERE / "figure.json").write_text(json.dumps({"parts": parts, "palettes": palettes}, indent=2))
    written.append(HERE / "figure.json")

    print(f"{len(parts)} parts, {len(palettes)} kits")
    for path in written:
        print(f"  wrote {path.relative_to(APP_ROOT.parent)}")
    if not js:
        print(f"  skipped {args.landing} (not a checkout)")


if __name__ == "__main__":
    main()
