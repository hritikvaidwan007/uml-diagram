# Flow / activity recipe

The Order Payment example (`examples/order-payment.puml`) is this family.
Structure a flow diagram as:

## Scaffolding

- `@startuml` … `@enduml`
- `title <Short Name — Subtitle>` top of file
- `skinparam backgroundColor #FFFFFF`, `Shadowing false`,
  `defaultFontSize 13`, `FontName Helvetica`
- `skinparam activity { … }` block setting box + diamond colors
  (see `assets/style.puml` for the full copy-paste)
- `start` then a neutral trigger box (`:User clicks;`)
- first decision as an `if (…?) then (BranchA) … else (BranchB) … endif`
- terminate each terminal path with `stop`
- `legend top left` at the end with the diagram's own meaning rows

## Element vocabulary

| You want to show | Write |
|---|---|
| neutral step | `:label;` |
| semantic step (color it) | `#HEX:label;` |
| "does A then B" pair | one box, two lines joined by `\n→` |
| decision | `if (Question?) then (Yes)` / `else (No)` |
| multi-outcome decision | `if (…) then (…) elseif (…) then (…) else (…) endif` |
| edge-case callout | `note right / callout text / end note` beside the relevant box |
| recorded event | a blue box; pair it with a green box that triggered it |
| rollback / failure | a red box; often followed by `stop` |
| downstream result | a teal box; list the surfaces with `·` bullets on `\n` lines |
| merge / join | let branches fall into a shared following `if`/box; PlantUML draws the join diamond automatically |

## Layout rules

- Keep the primary path reading top-to-bottom, roughly centered.
- Branches fan out left/right from a diamond, then reconverge — don't
  let a branch dangle to the far edge without a join.
- One `note` per edge-case; attach it `right` or `left` of the box it
  qualifies.
- Multi-line labels: cap at ~4 lines or split into two boxes.
- `→` pairs go on the second line of a two-line box: `action()\n→ side-effect`.
- Don't name the diagram's own colors in labels; the legend does that.

## Nesting

Decisions may nest, but keep nesting to a few levels — the Order Payment
example goes 2–3 deep. Beyond ~3, split the diagram into two and connect
them with a note.

## Sections (partition chips)

Use `partition` blocks when the flow branches into **named paths** the user
thinks about as separate — the Order Payment reference splits `Standard
order` from `Express order`. The house look is a **small gray chip** with
the path name at the top-left of the path's boxes.

- **Syntax: `partition "Path name" { … }` — not `|Path name|`.** The
  swimlane form `|name|` draws a full-width gray header *band*; the
  partition form draws the small chip label the reference shows.
- A `partition` may contain nested `if`/`else` and even `stop` (verified
  on the pinned jar) — the branch just ends inside its chip.
- **Side-by-side**: wrap each `then`/`else` arm of the branching diamond in
  its own `partition`, so the two chips sit next to each other under the
  diamond's edge labels:
  ```
  if (Order type?) then (Standard)
  partition "Standard order" { …arm A… }
  else (Express)
  partition "Express order" { …arm B… }
  endif
  ```
- **Stacked**: phases that run one after another (e.g. Ordering then
  Payment) are sequential `partition` blocks, not arms of one diamond.
- **Shared tails stay un-sectioned** — common boxes after the `endif`
  (commit check, dispatch, final `stop`) sit below the partitions with no
  chip.
- One partition per named path; don't partition every `if`.


## Gotchas (learned the hard way)

- **`@` in a label triggers PlantUML's icon syntax.** `if (@Admin only?)`
  renders the `@` word as a little image, not text. Quote it:
  `if ("@Admin only"?)` or reword to `admin only?` (drop the `@`).
- **Sticky notes do NOT interpret `\n`.** Activity box labels do; note
  bodies need real newlines (one line per physical line inside `note … end note`).
- **Hex color prefix goes before the colon, after the colon is wrong:**
  `#C8E6C9:label;` colors. `:label <<#C8E6C9>>` prints the hex as literal
  text inside the box (the deprecated form). If you see a hex code as
  visible text, the prefix went on the wrong side.
- **Diamond labels with `:` or `?` are fine; with `"` need quoting** if the
  question reads like a statement.
