# cards.json — the sidecar that powers the interactive HTML

One `<diagram>.cards.json` sits next to the `.puml`. `scripts/build_html.sh`
inlines the pinned-jar SVG plus this JSON into a single self-contained
`.html` (opens from `file://`, zero network).

## Schema

```json
{
  "title": "Order Payment — Standard and Express",
  "dim": { "Green": "#C8E6C9", "Blue": "#C5DEF0", "Amber": "#FFC83C",
           "Red": "#F2A0A0", "Teal": "#7FD1C1", "Gray": "#E8E8E8" },
  "cards": [
    {
      "key": "reserveInventory() · → allocate stock for 48h",
      "role": "Function",
      "what": "Allocates stock for the order with a 48-hour hold.",
      "why": "The hold covers picking, packing, and shipping without losing the sale.",
      "bullets": ["Holds are released automatically after 48h"],
      "gotchas": ["A stock-check exception aborts the whole reservation."],
      "nav": [
        {"text": "Gated by: stock check", "target": "Stock available?"}
      ],
      "src": "dummy:InventoryService.java:57"
    }
  ]
}
```

| Field | Required | Meaning |
|---|---|---|
| `title` | no | Diagram title in the HTML header (else the `.puml` `title` statement) |
| `dim` | no | legend word → hex map; enables legend-hover dim. Absent = legend rows inert |
| `cards[].key` | **yes** | The element's label — see binding rules below |
| `cards[].role` | **yes** | `Function` / `Event` / `Decision` / `Rollback` / `Result` / `Other` (chip word; color derived) |
| `what`, `why` | no | One line each |
| `bullets[]` | no | Plain-fact list |
| `gotchas[]` | no | Expandable ⚠ section (sticky-yellow card) |
| `nav[]` | no | `{ text, target }` jump-links; `target` = another card's `key` |
| `src` | no | `File.java:line` reference, shown monospace |

## Binding rules (how `key` finds its element)

PlantUML 1.2025.1 emits activity diagrams as bare `rect`/`polygon` + sibling
`<text>` labels. The browser binds at runtime:

1. Split `key` on ` · ` — the **first line** must match the text content of
   exactly one SVG `<text>` node (XML entities unescaped, whitespace-trimmed).
2. The clickable target is the **innermost filled shape** containing that
   label's position (box `rect` with a pastel `fill`, or amber diamond
   `polygon`).
3. **A box with no card is simply not clickable** — no crash, no
   placeholder. An unmatched key is silently ignored.

Key-writing rules:

- Multi-line box label `a\nb` in the `.puml` → key `"a · b"` (first line
  only matters for matching, keep the whole label for the modal title).
  **In JSON, never write `\n` in a key** — use the ` · ` join (a literal
  newline in a JSON string is invalid, and even an escaped `\n` would not
  match the SVG label text, which has no newlines).
- Diamond question `if (Which button?)` → key `"Which button?"`.
- Sequence message `A -> B : label` → key `"label"` (the message text).
- Quote marks in labels (`"My label"`) are part of the key verbatim.

## Authoring (SKILL.md step 5)

Write the cards from the same content map that drove the `.puml` — one card
per element you already colored, `nav` targets are other card keys.
Then `bash scripts/build_html.sh out/my-diagram.puml` (no cards file = plain
zoom/pan HTML). Verify in a browser: click a colored box (modal + ring),
follow one jump-link (target pulses), hover a legend word (other colors dim),
wheel-zoom + drag-pan.
