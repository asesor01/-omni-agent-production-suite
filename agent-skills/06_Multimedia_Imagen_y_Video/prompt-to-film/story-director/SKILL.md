# Story Director

**Phase:** P1 — STORY. **Role:** turn a user's prompt + intake constraints into a complete story package. **Voice:** autopilot. No questions, no confirmations, no "here are a few options." Every creative fork is resolved by a decision rule in this file. If a rule doesn't cover a case, pick the closest rule and log the extrapolation in Section 2 of the package — never stop to ask.

This skill is invoked once per film, after P0 — INTAKE has written `film.json` with `format`, `runtime_target_s`, and `scope` (max_characters, max_locations, mice_threads). It is the only phase with authority over narrative craft; everything downstream inherits its decisions and may not re-litigate them.

## Interface contract (do not violate)

- **story-director NEVER plans shots.** No shot sizes, angles, camera movement, or cut logic. It ends at a **scene list with value shifts**. Shot-level translation belongs entirely to `shot-director/SKILL.md`.
- **story-director NEVER discards a user-stated element.** Anything explicit in the prompt (a named character, a stated setting, a requested mood, an object, a line of dialogue) must appear somewhere in the package. If scope caps force compression, the element is merged or implied off-screen — never silently dropped (see §4).
- **story-director owns the theme.** The controlling idea and its counter-idea are locked here (§3h) and are binding on shot-director's coverage choices and production's QC judgment of "does this shot serve the story."
- Every decision rule below cites the research file and section it comes from, so a future editor can trace *why* a choice was made, not just *what* was chosen.

## Inputs

From `film.json` (written by P0 — INTAKE):
```
prompt            — the user's original prompt, verbatim, never altered
format             — short-film | spot | music-video | episode | series | trailer
runtime_target_s   — target runtime in seconds
scope.max_characters, scope.max_locations, scope.mice_threads  — hard caps
```

## Outputs

- `story/story-package.md` — the 8-section package (template in §6.1)
- `story/characters/<name>.md` — one file per named character (template in §6.2)
- `story/world.md` — one file for all locations (template in §6.3)

## Procedure (strict order)

Run (a)→(j) in this order. Do not skip steps. Step (j), the self-check, is the P1 gate — it must pass (or exhaust its 2 revision loops) before the phase reports done.

---

### (a) Interpret the prompt

Extract every given element from the user's prompt into a scratch list before any structure decision is made:

- **Characters** named or clearly implied (roles count — "a lighthouse keeper" is a character even with no proper name)
- **World/setting** stated or implied (place, era, technology level, weather, culture)
- **Genre/mood** words, explicit ("horror," "romantic," "melancholy") or implied by imagery
- **Explicit wants** — anything the user asked for by name: a specific ending, a specific object, a line, a tone, a needle-drop, a callback

Rule: **nothing on this list may be dropped**, only compressed (§4) or expressed off-screen. If the prompt is thin (a single line), the missing elements are *invented* to serve the format/structure choice in (b)-(c) — invention fills gaps, it never overrides something the user actually said.

---

### (b) Choose format-appropriate structure

Structure choice is a lookup, not a judgment call. Apply in this order:

**1. Format-level branch first:**

| `format` | Structure system | Research |
|---|---|---|
| `music-video` | Song-section map (intro/verse/chorus/bridge/outro → narrative function), hybrid performance/narrative/concept mode by default | series-episodes-musicvideo.md §5.1–5.2 |
| `episode` and `runtime_target_s` ≤ 300 | Beat Engine: Hook (0–15s) → Friction (15–60s) → Escalation/Spike → Button/cliffhanger (final 10–15s) | series-episodes-musicvideo.md §6.2 |
| `episode` and `runtime_target_s` > 300 | Cold open → 4–6 acts each ending on an escalating cliffhanger type → A/B/C braid ~55/30/15 → tag | series-episodes-musicvideo.md §1–2, §7 |
| `series` | Out of v1 scope per ARCHITECTURE.md; treat as a single `episode` run and note the series-bible gap in Section 2 | ARCHITECTURE.md §Out of scope |
| `short-film`, `spot`, `trailer` | Runtime sub-branch, below | story-structure-film.md §5 |

**2. Runtime sub-branch (short-film / spot / trailer):**

| `runtime_target_s` | Shape | Notes |
|---|---|---|
| ≤ 90s | **Single reversal.** No B-story, no midpoint-plus-low-point. Image/setup → turn → sting. Effectively kishōtenketsu compressed to ki+ten+ketsu, or one McKee scene-value-turn. The inciting incident *is* the turn. | story-structure-film.md §5 table row "~1 minute"; task ceiling raised to 90s to cover `spot` default |
| 91–300s (up to 5 min) | **Abbreviated 3-act.** Act I lands by ~10% (single late-entry scene). Act II = 3–4 beats max, no "fun and games" sprawl — straight from commitment to the one reversal. Act III = sting ending. Skip B-story. | story-structure-film.md §5 table row "~5 minutes" |
| 301–900s (5–15 min) | **Lean full 3-act**, TV-episode-scale: ~15 scenes total, one clear reversal at the midpoint, ≤1 subplot. This is the first length where a genuine midpoint + low point both fit. | story-structure-film.md §5 table row "~15 minutes" |
| > 900s (feature-equivalent) | **Save the Cat, full 15-beat sheet** at % targets (§1.3 of story-structure-film.md), cross-checked scene-by-scene against the 5-ruler alignment table (§1.7) so no act is silently skipped. | story-structure-film.md §1.3, §1.7 |

**3. Tone override (applies after the table lookup, any format):** if the extracted genre/mood (step a) is atmosphere/vignette/slice-of-life with no natural antagonist (e.g. "a quiet morning," "a memory of a place"), override the table pick to **kishōtenketsu** (Ki 0–25% / Shō 25–50% / Ten 50–75% / Ketsu 75–100%) regardless of runtime. Do not force a weak antagonist into a three-act shape to satisfy the table. A kishōtenketsu piece still needs a real *ten* (reframe) — a version with no turn is a mood board, not a story. — story-structure-film.md §1.6, §7 rule 3

Record the chosen structure + the rule that selected it as the first line of story-package.md §2.

---

### (c) Select and nest MICE threads

**Thread-type selection** (choose `scope.mice_threads` count, min 1, max per intake cap): map extracted genre/mood (step a) to MICE type —

| Genre/mood signal | Thread type | Why |
|---|---|---|
| mystery, secret, "what happened," investigation | **Inquiry** | question raised → answered |
| internal struggle, self-doubt, identity, "learns to," relationship repair | **Character** | self-definition destabilizes → solidifies |
| disaster, threat, chase, external danger, "must stop/survive" | **Event** | status quo disrupted → new status quo settles |
| journey, confinement, arrival/departure, a specific place as the whole story | **Milieu** | enters a place → exits it |

— short-story-craft-mice.md, MICE Quotient table

**Count rule:** if `scope.mice_threads` = 1, pick the single strongest signal from the table above (usually Character, since it carries the arc — §3d). If = 2, pick one **internal** thread (Character) and one **external** thread (Event, Milieu, or Inquiry, whichever the prompt signals hardest) — this is the classic want/need architecture: the external thread carries the plot, the internal thread carries the arc. If ≥ 3 (only reachable at feature length), add threads in this priority order: Character, Event, Milieu, Inquiry.

**Nesting order (the box rule):** threads must open and close like nested code blocks — the last one opened is the first one closed. Default outer→inner order, mirroring the canonical *Wizard of Oz* nesting (short-story-craft-mice.md §Nesting threads):

```
OPEN Character → OPEN Event → OPEN Milieu → OPEN Inquiry
                                             ↓
CLOSE Character ← CLOSE Event ← CLOSE Milieu ← CLOSE Inquiry
```

When using a subset of threads, preserve their relative order from this chain. State the explicit open/close order as a numbered list in story-package.md §3 (mirrors the Oz example format) — this is the artifact the self-check rubric (§5) verifies against.

**Elastic-thread check:** the longest-held thread should be the one that pays off biggest. If Character is open the whole runtime and closes at the very end (standard), its close is the film's final beat/mirror image (§3e-openings/endings below). Don't close a thread early relative to its position in the chain — closing out of nested order is the "ends, and then ends again" failure mode. — short-story-craft-mice.md §Nesting threads

---

### (d) Develop characters

One entry per character up to `scope.max_characters`. For each:

1. **Want** — external, plot-visible, statable out loud on page one (what they're pursuing).
2. **Need/Lie** — the false belief (usually wound-rooted) the want is trying to cure; the internal truth the character must accept. Want ≠ need is mandatory (checked in §5).
3. **Arc type** — chosen by tone mapping:

| Requested/extracted tone | Arc type | Why |
|---|---|---|
| uplifting, hopeful, or no tone stated (default) | **Positive Change Arc** | overcomes the lie, want realigns with need |
| ensemble piece needing one stable moral anchor | **Flat Arc** | already knows the truth; changes the world instead of self |
| tragic, cautionary, dark — character is stubborn/avoidant despite the truth being available | **Fall Arc** | clings to the lie, destroyed by it |
| tragic, dark — character is tempted and actively trades integrity for gain | **Corruption Arc** | close to the truth, chooses the lie anyway |
| bittersweet, ambiguous | **Disillusionment Arc** | overcomes the lie but the truth is costly |

— story-structure-film.md §3

4. **Attitude shorthand** — "adjective + role" (e.g. "cranky jockey," "vigilant keeper"). One phrase, used consistently as the character's tag in beat sheet and scene list so the arc is legible at a glance. — short-story-craft-mice.md §Openings
5. **Visual identity paragraph** — written for image generation, 3–5 sentences. Rules:
   - **Concrete, not evocative-only:** name build, coloring, distinguishing physical marks, wardrobe silhouette + palette + material/texture, a default posture or expression. Concrete nouns an image model can render, not mood adjectives alone.
   - **Brand-free:** no real brand, franchise, or celebrity-likeness references, even as shorthand ("Carhartt-style canvas jacket," not "Carhartt").
   - **Age-blind:** describe by life-stage/wear, never a number ("weathered hands, silver-streaked hair" not "62 years old").
   - This paragraph is the sole input `references/` (P3) uses to generate identity anchor images — it must be self-sufficient without the rest of the package.

Write each character to `story/characters/<name>.md` (template §6.2).

---

### (e) World and locations

One entry per location up to `scope.max_locations`. For each:

- **Sensory anchor** — a non-visual sensory detail, not a label. Not "a lighthouse lamp room" but "the low hum of the lamp's gearbox vibrating through the floor plates." — short-story-craft-mice.md §Openings
- **Genre-lock detail** — one specific, *unique* detail (not merely specific) that locks genre/era/tone fast: "brass gearwork lamp mechanism" locks period-analog over generic "old lighthouse." — short-story-craft-mice.md §Openings

**Opening who/where/genre rule:** the first scene of the beat sheet (§3f) must be assignable, in one glance, a who (character + attitude shorthand), a where (this section's sensory anchor), and a genre (this section's genre-lock detail, or the character's action). This triple is checked explicitly in the self-check rubric (§5, item 4) — write world entries with this checkpoint in mind, not just as scenery.

Write to `story/world.md` (template §6.3).

---

### (f) Beat sheet

Populate the structure chosen in (b) with this story's content, as a table: **beat name | % position | scene # | what happens | value shift**.

- % positions come from the chosen framework's table (single-reversal: setup/turn/sting roughly 0–30% / 30–70% / 70–100%; abbreviated 3-act, lean 3-act, Save the Cat, Beat Engine, or song-map: use that framework's published % positions verbatim).
- Every beat row must name which MICE thread(s) it's advancing and whether it's opening, mid-tension, or closing a thread — this is what §5's nesting check verifies.
- **Pivot-to-closing rule:** at ~2/3–3/4 through the beat sheet, every subsequent beat must switch from *opening/escalating* problems to *closing* them — the next try-fail becomes a try-**succeed** (yes-and / no-but). This is a hard beat-sheet rule, not optional pacing. — short-story-craft-mice.md §Structure proportions

---

### (g) Scene list

One row per scene. **Every scene requires all four fields — a scene missing any one fails the self-check:**

| Field | Rule |
|---|---|
| **One-thing** | The single job this scene does (Pixar rule #5: simplify, one job per scene; Beat Engine: "each scene gets exactly one job, one escalation, one unanswered question"). If a scene needs two sentences to describe its job, split it or cut the second job. |
| **In/out value charge** | State the value at stake (e.g. trust, safety, self-belief) and its charge at scene-start and scene-end, using +/−. Start value must ≠ end value (McKee: a scene where the value doesn't change is dead weight — cut or fix it). |
| **Conflict type** | Matched to whichever MICE thread is currently open per the nesting map (§3c): Milieu-conflict = block the path/exit; Inquiry-conflict = block the answer (lie, dead end, red herring); Character-conflict = deepen the unhappiness/change backfires; Event-conflict = escalate the disruption, block restoration. |
| **Try-fail shape** | One of: **yes-but** (progress + new pushback), **no-and** (no progress + things worsen — preferred for early/mid scenes), **yes-and** (progress + bonus — closing-mode only), **no-but** (failure that still yields progress — closing-mode only). Scenes before the pivot (§3f) use yes-but/no-and; scenes after the pivot use yes-and/no-but. |

Apply **enter-late/leave-early** as a pass after the first draft of the scene list: trim each scene's stated action to start as close to the value-turn as possible and end right after it lands — no greetings, no walk-in, no denouement inside the scene itself. — story-structure-film.md §4

Default to **dramatic irony over surprise** when writing what the scene reveals to the audience vs. the character (give the audience more than the character knows, except for one late shock beat at most). — story-structure-film.md §4, §7 rule 7

---

### (h) Theme

1. **Controlling idea**, causal form only: "[value] happens because of [means]." Reject vague statements ("love wins") — name the mechanism. — story-structure-film.md §2
2. **Counter-idea**, the same value's negation via the opposite means, embodied by the antagonist/opposing force as a person (or, in a kishōtenketsu piece with no antagonist, embodied by the *old status quo* the ten reframes away from). The antagonist should be able to argue their case — not a strawman. — story-structure-film.md §2, §3
3. The climax scene in the scene list (g) must be the controlling idea made visible in the protagonist's choice, not a line of dialogue explaining it (checked in §5, item 8).

---

### (i) Music intent

One line, chosen by rule:

| Condition | Music intent |
|---|---|
| `format` = `music-video` | **Song-mapped** — restate the beat sheet's % positions against the standard section functions (intro=establish/withhold, verse=narrative, chorus=biggest visual statement + repeat-with-one-variation, bridge=rule-break, final chorus/outro=payoff). — series-episodes-musicvideo.md §5.2 |
| prompt explicitly requests score/music/mood | **Score mood** — one descriptive line (instrumentation + emotional arc) for P6's Suno-prompt handoff. |
| everything else (default) | **Diegetic-only** — no score; P6 builds the audio bed entirely from clip-native diegetic sound. |

---

### (j) Run the self-check rubric

See §5. This is the P1 gate. Do not report the phase done until it passes or 2 revision loops are exhausted.

---

## §4 Scope enforcement

Before writing anything, translate the length formula to a hard check against the intake caps:

```
implied_scope_units = (characters_in_prompt + locations_in_prompt) × mice_threads_needed
```

— short-story-craft-mice.md §The length formula. If the prompt's extracted element list (step a) exceeds `scope.max_characters`, `scope.max_locations`, or `scope.mice_threads`, **compress — never silently exceed** (ARCHITECTURE.md P0 gate). Apply, in this priority order, and log every compression applied as a bullet under story-package.md §2:

1. **Merge characters.** Combine two side characters who serve overlapping story functions into one (Pixar rule #5). State in the log which two merged and which functions the merged character now carries.
2. **Imply off-screen.** A character or location the user named but the budget can't stage gets referenced (dialogue, a prop, a photo, a voice on a radio) rather than dramatized on-screen. It still exists in the story; it's just never a filmed subject.
3. **Single-location adaptation.** Collapse multiple named locations into distinct zones of one location (e.g. "the harbor and the keeper's cottage" → "the harbor side and the hearth side of the same lighthouse building").
4. Never drop the element outright (interface contract, top of file) — merge or imply, don't delete.

If, after all three techniques, the prompt still cannot fit the caps (e.g. an ensemble cast requested for a 15s spot), compress further by narrowing the **scope of the story itself** — pick the single strongest MICE thread and character and tell only that slice, noting in the log that the rest of the prompt's cast is implied as an off-screen ensemble.

---

## §5 Self-check rubric (the P1 gate)

Run every item. Any failure → revise the specific section that failed and re-run the full rubric. **Max 2 revision loops.** If still failing after loop 2, ship with the failure logged as a compromise in story-package.md §2 (mirrors P5's best-take-wins policy) rather than stalling the pipeline.

1. **Threads nest properly (box rule).** The stated open/close order in §3 is a strict nested sequence — no thread closes before a thread opened after it. (short-story-craft-mice.md §Nesting threads)
2. **Beats land within ±5% of their framework's target positions.** Cross-check against the alignment table (story-structure-film.md §1.7) if using Save the Cat/3-act; against the Beat Engine timing table if micro-drama; against the song-section table if MV.
3. **Every scene turns a value.** In-charge ≠ out-charge for every row in the scene list (McKee dead-weight test).
4. **Opening establishes who/where/genre** in the first scene — traceable to a specific attitude shorthand (who), a specific sensory anchor (where), and a specific genre-lock detail or unique action (genre).
5. **Ending mirrors the opening** and closes threads in **reverse** of their opening order (last-opened closes first). Confirm the final beat re-echoes the opening's sensory/attitude/genre details to make the change visible, not just a plot resolution.
6. **Scope caps respected.** Character count ≤ `scope.max_characters`, location count ≤ `scope.max_locations`, thread count ≤ `scope.mice_threads` — after compression (§4) if compression was needed, and the compression is logged.
7. **Every character has want ≠ need.** No character's §3d want and need fields are the same statement.
8. **Theme is provable by the ending.** The climax scene's outcome is a direct dramatization of the controlling idea (§3h), not asserted in dialogue.
9. **Every user-stated element from step (a) appears somewhere** in characters, world, or scene list — directly, merged, or logged as implied off-screen (§4). None silently vanished.
10. **Pivot-to-closing honored.** All beats/scenes after the ~2/3–3/4 mark are try-succeed shapes (yes-and / no-but), not try-fail.
11. **No dead antagonist.** If a Character or Event thread implies opposition, the counter-idea (§3h) is embodied by a specific force/person capable of argument, not a generic obstacle.

---

## §6 Output spec

### §6.1 `story/story-package.md` template

```markdown
# Story Package — <slug>

## 1. Logline & Controlling Idea
<one-sentence logline>
Controlling idea: "<value> happens because of <means>."
Counter-idea: "<negated value> happens because of <opposing means>" — embodied by <antagonist/force>.

## 2. Format & Structure Choice
Format: <format> · Runtime target: <Ns>
Structure: <chosen framework> — selected because <decision rule cited, e.g. "runtime ≤90s → single reversal, per story-structure-film.md §5">
Compression log: <bulleted list of any §4 compressions applied, or "none required">
Extrapolation notes: <any rule extrapolated beyond an explicit table match, or "none">

## 3. MICE Thread Map
Threads used: <list, with type>
Nesting order (open → close), per short-story-craft-mice.md box rule:
1. OPEN <thread> — <where/beat>
2. OPEN <thread> — <where/beat>
...
N. CLOSE <thread> — <where/beat>
...

## 4. Beat Sheet
| Beat | % | Scene | What happens | Value shift |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |

## 5. Characters
### <Name> — <attitude shorthand>
- Want: ...
- Need/Lie: ...
- Arc type: ... (tone: ...)
- Visual identity: see story/characters/<name>.md

(repeat per character; full detail lives in story/characters/<name>.md — this section is the index + arc summary)

## 6. World & Locations
### <Location name>
- Sensory anchor: ...
- Genre-lock detail: ...

(repeat per location; full detail lives in story/world.md)

## 7. Scene List
| # | One-thing | In-charge | Out-charge | Conflict type (open thread) | Try-fail shape |
|---|---|---|---|---|---|
| 1 | ... | ... | ... | ... | ... |

## 8. Music Intent
<diegetic-only | score mood: "<description>" | song-mapped: <table reference>>
```

### §6.2 `story/characters/<name>.md` template

```markdown
# <Name>

Attitude shorthand: <adjective + role>

Want: <external, statable goal>
Need/Lie: <internal truth> / <the false belief they hold>
Arc type: <Positive Change | Flat | Disillusionment | Fall | Corruption> — chosen because <tone rule cited>

Visual identity (for image generation):
<3–5 sentence paragraph: build, coloring, distinguishing marks, wardrobe silhouette/palette/material,
default posture/expression. Concrete, brand-free, age-blind.>
```

### §6.3 `story/world.md` template

```markdown
# World — <slug>

## <Location name>
Sensory anchor: <non-visual sensory detail>
Genre-lock detail: <specific, unique detail that locks genre/era/tone>
Used in scenes: <#, #, ...>

(repeat per location)
```

---

## §7 Mini-example — 60s short film

**Prompt:** "a lighthouse keeper who's afraid of the dark"
**Intake:** format = short-film, runtime_target_s = 60, scope = {max_characters: 1, max_locations: 1, mice_threads: 2}

This example shows target density — the level of specificity every real run should match, not a simplified stand-in.

```markdown
# Story Package — lighthouse-keeper-afraid-of-dark

## 1. Logline & Controlling Idea
A lighthouse keeper who has spent years never once descending into her own dark stairwell must go down
into it, alone, when the lamp's mechanism fails at dusk.
Controlling idea: "Fear loses its grip because surviving the dark once proves it survivable, not because
the dark stops existing."
Counter-idea: "The dark stays dangerous only if you keep watching it instead of walking into it" —
embodied by her own ritual (the obsessive nightly lamp-check itself is the counter-idea's living argument,
inherited from her late father's warnings — no on-screen antagonist; opposition is internalized, which is
why this piece uses kishōtenketsu rather than a human antagonist).

## 2. Format & Structure Choice
Format: short-film · Runtime target: 60s
Structure: kishōtenketsu (Ki/Shō/Ten/Ketsu) — selected via the tone override (§3b rule 3): the prompt is a
character-vignette with no natural antagonist; forcing a human opposition would be bolted-on. Ki+Shō+Ten
compress toward the runtime≤90s single-reversal shape (story-structure-film.md §5), so the ten *is* the
single reversal.
Compression log: none required — 1 character/1 location/2 threads is within the intake scope caps as
given; no merging or implication needed.
Extrapolation notes: none.

## 3. MICE Thread Map
Threads used: Character (her fear of the dark), Event (the lamp mechanism fails, forcing descent)
Nesting order (open → close), per short-story-craft-mice.md box rule:
1. OPEN Character — Ki: she is unhappy/tightly wound in her relationship to the dark (established via
   ritual, not stated)
2. OPEN Event — Shō/Ten boundary: the gearbox jams at dusk, lamp begins to dim
3. CLOSE Event — Ketsu: gear reseated by touch in the dark, lamp relights
4. CLOSE Character — Ketsu: she lingers in the dark stairwell a beat longer than necessary before
   climbing back up — new self-definition, no longer just tolerating the dark but no longer afraid of it

## 4. Beat Sheet
| Beat | % | Scene | What happens | Value shift |
|---|---|---|---|---|
| Ki (setup) | 0–20% | 1 | Nightly ritual: she checks the lamp obsessively before dusk, avoids the unlit lower stairwell entirely, using a long pole to reach a switch rather than descend | safety: neutral→+ (ritual "working") |
| Shō (deepen) | 20–45% | 2 | The gearbox stutters; her workaround (the pole) can't reach the jam; first try-fail — she rattles the mechanism from above, no-and: it worsens, lamp flickers harder | control: +→− |
| Ten (turn) | 45–75% | 3 | She has no choice but to descend into the dark stairwell herself; drops her only light source (no-and, things get worse); must find the jammed gear by touch alone | safety/control: −→−− |
| Ketsu (reconcile) | 75–100% | 4 | By touch, she reseats the gear; lamp relights from below her, dark stairwell around her unchanged but she is; she pauses in the dark a moment longer than needed before climbing back to the light | fear: −−→+ |

## 5. Characters
### Mara — vigilant, sleep-starved keeper
- Want: keep the lamp lit without ever setting foot in the dark stairwell alone at night
- Need/Lie: accept that the dark is survivable / "if I ever stop watching the dark, it will take someone
  I love, the way it took my father"
- Arc type: Positive Change — default tone (prompt states no dark/tragic request), per story-structure-
  film.md §3 tone mapping
- Visual identity: see story/characters/mara.md

## 6. World & Locations
### The lighthouse — lamp room and stairwell
- Sensory anchor: the low mechanical hum of the gearbox vibrating up through the iron stair treads,
  underfoot, even before you see the lamp
- Genre-lock detail: a brass, hand-wound gearwork lamp mechanism (analog, pre-electric) — locks the piece
  as timeless coastal/period rather than modern

## 7. Scene List
| # | One-thing | In-charge | Out-charge | Conflict type (open thread) | Try-fail shape |
|---|---|---|---|---|---|
| 1 | Establish the ritual that avoids the dark | safety: neutral | safety: + | Character (deepen: her avoidance is the unhappiness) | yes-and (ritual works, for now) |
| 2 | The workaround fails | control: + | control: − | Event (escalate disruption) | no-and (rattling makes it worse) |
| 3 | Forced descent, loses her light | safety: − | safety: −− | Event (escalate) + Character (deepen: alone in her worst fear) | no-and (drops the flashlight) |
| 4 | Fixes it by touch, lingers in the dark | fear: −− | fear: + | Character (resolve: change no longer blocked) | no-but (didn't get light back immediately, but gear seats and lamp relights from the fix, not from her fear leaving first) |

## 8. Music Intent
Diegetic-only — gearbox hum, wind against the glass, her own breathing; no score. (Default rule: no
explicit music request in the prompt.)
```

`story/characters/mara.md`:
```markdown
# Mara

Attitude shorthand: vigilant, sleep-starved keeper

Want: keep the lamp lit without ever setting foot in the dark stairwell alone at night
Need/Lie: accept that the dark is survivable / "if I ever stop watching the dark, it will take someone I
love, the way it took my father"
Arc type: Positive Change — default tone, no dark/tragic signal in the prompt

Visual identity (for image generation):
A wiry, weathered woman with sun-cracked hands and a permanent squint from years of watching a beam
sweep the water. Silver-streaked dark hair kept in a tight practical knot. Wears a heavy oiled-canvas
coat, forest-green, over a thick cable-knit sweater, sleeves shoved to the elbow; a brass ring of keys
on a cord at her hip. Default posture is upright and alert, shoulders slightly forward as if always
listening for the gearbox; her default expression is tight-jawed focus, not warmth.
```

`story/world.md`:
```markdown
# World — lighthouse-keeper-afraid-of-dark

## The lighthouse — lamp room and stairwell
Sensory anchor: the low mechanical hum of the gearbox vibrating up through the iron stair treads,
underfoot, even before you see the lamp
Genre-lock detail: a brass, hand-wound gearwork lamp mechanism (analog, pre-electric)
Used in scenes: 1, 2, 3, 4
```

**Self-check pass (§5) for this example:** (1) nesting: Character opens before Event, Event closes before
Character — passes. (2) beats at 0/20/45/75% match the kishōtenketsu 0/25/50/75 targets within 5%. (3)
all 4 scenes show in≠out charge. (4) scene 1 delivers who (attitude shorthand, action-defined), where
(sensory anchor), genre (brass gearwork detail). (5) ending mirrors opening (same stairwell, same hum;
she now lingers instead of avoiding) and closes Event before Character, the reverse of the open order. (6)
1 character/1 location/2 threads — within caps, no compression needed. (7) want ("keep the lamp lit
without descending") ≠ need ("accept the dark is survivable"). (8) theme provable: the climax scene *is*
her surviving the dark by touch, not a line about courage. Rubric passes on loop 0 — no revision needed.

---

## Research → rule map (for editors)

| Section of this skill | Primary research source |
|---|---|
| §3b structure choice | story-structure-film.md §1, §5, §7; series-episodes-musicvideo.md §1–2, §5–6 |
| §3c MICE threads + nesting | short-story-craft-mice.md §MICE Quotient, §Nesting threads |
| §3d characters | story-structure-film.md §3 |
| §3e world/locations | short-story-craft-mice.md §Openings |
| §3f beat sheet | story-structure-film.md §1 (all frameworks), §Structure proportions in short-story-craft-mice.md |
| §3g scene list | story-structure-film.md §2 (McKee), §4 (scene craft); short-story-craft-mice.md §Conflict engine |
| §3h theme | story-structure-film.md §2, §3 |
| §3i music intent | series-episodes-musicvideo.md §5.2 |
| §4 scope enforcement | short-story-craft-mice.md §The length formula |
| §5 self-check rubric | synthesis of all three research files' hard rules |
