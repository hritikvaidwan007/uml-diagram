# Palette — fixed swatch set, per-diagram meanings

The swatch set is **fixed across all puml-explainer diagrams**. What a color
*means* is assigned per diagram and printed in that diagram's legend table.
This is what makes a family of diagrams read as one system.

## Swatches

| Swatch hex | Border/ink | Default meaning | Typical use |
|---|---|---|---|
| Green `#C8E6C9` | `#4C9F50` | Function (action with side-effect) | key steps that write state / call a service |
| Blue `#C5DEF0` | `#5B84B1` | Registered/recorded event (data landing somewhere) | "event registered", "record emitted" |
| Amber `#FFC83C` | `#333333` | Decision | `if (…)` diamonds only |
| Red `#F2A0A0` | `#C0392B` | Rollback / failure / denial | exception paths, 401/403, ROLLBACK |
| Teal `#7FD1C1` | `#2E9E8F` | Downstream-visible result / dispatch | "Visible in …", best-effort delivery |
| Gray `#E8E8E8` | `#999999` | Routing / bookkeeping | merge points, counts, neutral results |
| White (default) | `#333333` | Plain process step | neutral actions with no semantic |
| Yellow note `#FFF2B2` | `#D9C24B` | Sticky-note callout | edge cases, caveats, "omit X" rules |
| Black/white circle | — | Start / End | diagram entry (`start`) and exit (`stop`) |

## Shape & typography rules

- **Square boxes** — `skinparam roundCorner 0` (the reference is square,
  not rounded).
- **Non-bold text** — `skinparam defaultFontStyle normal` at `defaultFontSize 14`.
- **More canvas** — `skinparam padding 6` on boxes, render at `-Sscale=3`
  (the reference canvas is generous; boxes read large, not cramped).
- **Sections (partition chips)** — when a flow genuinely branches into
  named paths (e.g. `Standard order` vs `Express order`), draw them as
  `partition "Path name" { }` blocks — **not** the `|Path name|` swimlane
  form (that draws a full-width gray band, not the small chip the
  reference shows). The partition chip is tinted light gray via
  `skinparam partition { BackgroundColor #E8E8E8; BorderColor #999999;
  FontColor #1A1A1A }`. The primary path owns `start`; each branch arm
  gets its own chip; the shared tail sits below the partitions
  un-sectioned. See `references/flow-recipe.md` § Sections.

## How to apply (syntax, version-pinned)

- **Colored box** (new activity syntax, PlantUML 1.2025.1):
  `#C8E6C9:label text here;` — hex prefix, colon, label, semicolon.
  Multi-line: put `\n` inside the label, one idea per line.
- **Decision diamond:** plain `if (Question?) then (Yes) … else (No) … endif`.
  The amber fill comes from
  `skinparam activity DiamondBackgroundColor #FFC83C` in the preamble —
  don't try to color the diamond inline.
- **Sticky note:**
  ```
  note right
    one-line callout
  end note
  ```
  with `skinparam NoteBackgroundColor #FFF2B2` / `NoteBorderColor #D9C24B`
  in the preamble.
- **Section header:** `partition "Path name" { … }` — small gray chip, not the `|Path|` band.

## Legend table

Always `legend top left`, always one `|Color|Meaning|` header row, one row
per swatch actually used in the diagram. Skip roles that don't appear.
The Color cell is a **cheerful word chip**: the color name written in
black on the swatch's own pastel fill, via the `<back:#HEX>Word</back>`
markup:

```
legend top left
|Color|Meaning|
|<back:#C8E6C9>Green</back> |Function|
|<back:#C5DEF0>Blue</back> |Recorded event|
|<back:#FFC83C>Amber</back> |Decision|
|<back:#F2A0A0>Red</back> |Rollback|
|<back:#7FD1C1>Teal</back> |Downstream result|
|<back:#E8E8E8>Gray</back> |Routing and bookkeeping|
endlegend
```

- `<back:#HEX>Word</back>` fills the word's background with the pastel and
  keeps the word black — this is the reference look. Do not use
  `<color:#HEX>text</color>` (colored text on white: duller) and not the
  `■■■` glyph rows (superseded).
- The word is the color name (Green/Blue/Amber/Red/Teal/Gray); the Meaning
  column carries the diagram-specific assignment.
- `{#HEX}` as a cell fill renders as literal text in this PlantUML
  version — avoid it.

## Version pin

`#HEX:label;` renders correctly on **PlantUML 1.2025.1**. On 2026 releases the
prefix is deprecated: boxes silently come out white and a banner is printed to
stderr. If you ever see white boxes where color was intended, check which jar
did the render — that is the first suspect, not your source.
