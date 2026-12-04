---
name: puml-explainer
description: "Generate presentation-quality PlantUML diagrams — flow/activity walkthroughs and sequence diagrams — with a fixed pastel semantic palette (colored boxes, amber decision diamonds, sticky-note callouts, color-swatch legend table) matching the user's house diagram style. Use when the user asks for a PlantUML / .puml diagram, a process or flow walkthrough 'with a legend', a sequence diagram 'in my style', or wants to explain a code path / auth model / audit flow as a colored diagram like the Order Payment example."
---

# puml-explainer

Produce PlantUML diagrams in the house visual language: white background, **square** boxes (not rounded), **non-bold** text at a generous size, pastel semantic box colors, amber decision diamonds, `→` inside labels for "does X then Y" pairs, sticky-note callouts for edge cases, **section chips (partition blocks)** when a flow branches into named paths, and a cheerful color-name-chip legend table top-left.

**Reference anchor:** `examples/order-payment.png` is the canonical look. Every diagram you produce is measured against it.

## Version pin (critical)

Color syntax `#HEX:label;` **silently stops coloring boxes in PlantUML ≥ 2026 releases** (they render white with no warning). This skill pins **PlantUML 1.2025.1**.

- Jar cache: `~/.local/share/puml-explainer/`
  - `plantuml-1.2025.1.jar` — the pinned jar (download from
    `https://github.com/plantuml/plantuml/releases/download/v1.2025.1/plantuml.jar`)
  - never render with a `latest`/unpinned jar
- Render via the wrapper: `scripts/render.sh <input.puml> [output.png]`
  - the script auto-downloads the pinned jar if missing, then runs
    `java -jar … -png -Sscale=2 <in> [out]`
- Requirements: `java` on PATH, `dot` (Graphviz) on PATH, network access
  once for the jar download.

## Workflow

1. **Settle content.** Extract the flow from the user's prose or the
   codebase. For each element, assign a palette role — green function,
   blue event, amber decision, red failure/rollback, teal result/dispatch,
   gray routing, yellow sticky note. Only ask the user one question if a
   decision's Yes/No meanings are genuinely ambiguous.
2. **Write the `.puml` source.**
   - Start from `assets/style.puml` (the full preamble: skinparams, note
     colors, legend table helper) — copy it, then add your flow.
   - Flow/activity family: follow `references/flow-recipe.md`.
   - Sequence family: follow `references/sequence-recipe.md`.
   - Palette rules live in `references/palette.md` — read it before
     writing any colored box.
3. **Render.** `bash scripts/render.sh out/my-diagram.puml`
   - PNG at scale 3 (bigger, crisper boxes — the house canvas size).
   - Also renders an SVG for embedding.
   - For the interactive HTML export, use `scripts/build_html.sh out/my-diagram.puml`
     instead — it renders the SVG and inlines it + the sidecar cards JSON into one
     self-contained `.html` (see step 5).
4. **Verify by looking.** Open the PNG. The diagram passes only when:
   - every box is actually its intended pastel color (not white)
   - boxes are **square** (no rounded corners) and **text is not bold**
   - decision nodes are amber diamonds
   - named paths are drawn as **partition chips** (`partition "Name" { }`),
     and the shared tail sits below the partitions un-sectioned
   - the legend table sits top-left, with a cheerful word-chip per row
     (`<back:#HEX>Green</back>` style, word in black on its pastel fill)
   - no edge label crosses box text; no arrowhead lands inside text
   - sticky notes are on their own curly yellow cards, not inside boxes
   - start/end circles and `→` inside labels match the reference
   If anything is off, fix the source and re-render. This loop is cheap;
   shipping a diagram with white boxes or rounded corners where the
   reference is square is not.
5. **Author the cards JSON + build the interactive HTML.**
   - Write `<diagram>.cards.json` next to the `.puml` from the *same content
     map* that drove the diagram — one card per element you already colored.
     `key` = the element's label (multi-line labels joined with ` · `);
     `nav` targets are other cards' `key`s; `dim` mirrors the legend
     (word → hex). Schema + binding rules in `references/cards-schema.md`.
     A box with no card is simply not clickable — don't force one.
   - `bash scripts/build_html.sh out/my-diagram.puml` → one self-contained
     `.html` (inlined SVG + cards + CSS/JS, opens from `file://`, no network).
   - **Verify by clicking in a browser**: a colored box opens the centered
     modal (ring on the box), a `→` jump-link switches cards and pulses the
     target, hovering a legend word dims the other color families, wheel
     zoom + drag pan work. Missing cards file still builds (plain zoom/pan).
6. **Deliver.** Hand over the three artifacts: `.puml` source + `.png` +
   `.html` (and `.cards.json` if you want it diff-able). Note the reference
   path so the user can diff the look:
   "This follows the house style in `examples/order-payment.png`;
   the interactive version is `examples/order-payment.html`."

## Family rules

- **Every diagram carries its own legend table.** Colors are a fixed
  swatch set; the *meaning* of each color is assigned per diagram and
  stated in that diagram's legend.
- **Sticky notes for edge cases / caveats only** — not for every box.
  One or two per diagram reads; five feels like a wall.
- **`→` inside a label** joins "the action it triggers" to the box
  (e.g. `reserveInventory()\n→ allocate stock for 48h`).
- **Decision outcomes** are labeled on the diamond's outgoing edges
  (`Yes` / `No` / `Exception` / `Normal response`), not inside the diamond.
- **Sections** — when the flow branches into named paths, draw them as
  partition chips (`partition "Path" { }`), never the `|Path|` swimlane
  form (that draws a full-width gray band, not the small chip). Details
  in `references/flow-recipe.md` § Sections.
- **Termination** uses the classic `stop` circle, not a `:Done;` box.
- **Multi-line box labels** use `\n` inside the label string, one idea
  per line (sticky-note bodies use real newlines, not `\n`).
- **Square, non-bold, generous** — `roundCorner 0`,
  `defaultFontStyle normal`, `padding 6`, render `-Sscale=3`.

## What NOT to do

- Don't round corners or bold text — the house style is square + normal
  weight (both are one skinparam away from the default, so re-check the
  preamble).
- Don't use the `|Path|` swimlane form for sections — it draws a
  full-width gray header band; the house style is the small
  `partition "Path" { }` chip.
- Don't introduce a 7th color outside the fixed palette. If a new
  semantic is needed, reuse the closest existing role and state it in
  the legend, rather than inventing a new hue.
- Don't drop `skinparam Shadowing false` — the reference is flat.
- Don't render with the unpinned/latest jar; the colors will silently
  come out wrong (see Version pin).
- Don't use the old `■■■` glyph-row legend — superseded by the
  `<back:#HEX>Word</back>` cheerful word-chip cells.

## Trigger examples (any of these → run this skill)

- "make me a plantuml diagram of X"
- "explain this flow like the order payment one"
- "give me a sequence diagram of a warehouse dispatch in my style"
- "draw the rollback path with a legend"
