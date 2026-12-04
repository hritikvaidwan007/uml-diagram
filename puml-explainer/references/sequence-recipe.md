# Sequence recipe

Same palette, same legend, but time-ordered actor↔actor calls. Use when the
question is "who calls whom, in what order, and what comes back" — not
"what are the steps."

## Scaffolding

- `@startuml` … `@enduml`
- `title <Short Name — Subtitle>`
- `skinparam backgroundColor #FFFFFF`, `Shadowing false`, `defaultFontSize 14`,
  `defaultFontStyle normal`, `roundCorner 0`, `padding 6`
- Declare actors/participants up top, in call order left→right:
  `actor "User" as U`, `participant "Gateway" as G`,
  `participant "Service" as S`
- One `skinparam` block for sequence colors:
  ```
  skinparam sequence {
    ParticipantBackgroundColor #FFFFFF
    ParticipantBorderColor #333333
    ArrowColor #333333
    LifeLineBorderColor #333333
    NoteBackgroundColor #FFF2B2
    NoteBorderColor #D9C24B
  }
  ```

## Applying the palette in a sequence

Sequence actors stay white (the *calls* carry the meaning), and color
rides on **notes**, **dividers**, and **self-call labels** — the one place
the swatch set is meaningful for sequence:

- **Semantic call** — annotate the important arrow with a sticky note in
  the matching role color, not by recoloring the actor:
  ```
  G -> S : validate(order)
  note right of S
    decision point
  end note
  ```
- **Denied / rollback** — mark the rejection or rollback arrow with a red
  note or a red divider:
  ```
  S --> U : 403 rejected
  note right of S #F2A0A0
    rollback: no write committed
  end note
  ```
  (The `note … #HEX` suffix colors a single note — the sequence
  equivalent of `#HEX:label;`.)
- **Recorded / registered event** — a blue note on the persistence call:
  ```
  S -> DB : INSERT events
  note right of DB #C5DEF0
    1 event registered
  end note
  ```
- **Downstream-visible result** — a teal note on the final "visible to
  user" call.

## Grouping

- Wrap related exchanges in `rectangle` (the sequence family of the flow
  recipe's partitions). Keep headers plain; the reference doesn't tint
  them.
- Use a `divider` line for a major phase break (e.g. "Authentication"
  then "Authorization").

## Layout rules

- Actors left→right in call order; the most-remote callee on the far
  right.
- One note per semantic arrow; don't narrate every line — the note set
  is the legend's audience.
- Return arrows (`-->`) for responses; solid (`->`) for requests.
- Terminate with each actor's lifeline ending; no explicit `stop`.

## Legend

Same `legend top left` table as flow, with the meanings this diagram's
notes use (Decision / Rollback / Event / Result / Routing, whichever
appear).

## Gotchas

- **`stop` is top-level only** in a sequence diagram. Do not place it
  inside an `alt`/`else`/`opt`/`loop` block — PlantUML errors at that
  line. The terminating 401/403 response arrow already conveys where the
  call ends; omit in-block `stop`.
- **Note bodies ignore `\n`.** Like sticky notes in the flow family, a
  multi-line sequence note needs one physical line per sentence, not
  `\n` escapes:
  ```
  note right of S
    no service reached,
    no write committed
  end note
  ```
- **`@` triggers the icon syntax** in any label or question text
  (sequence question text is an exception — it's inside `alt`/`note`,
  but still). Quote or reword as in the flow recipe.
