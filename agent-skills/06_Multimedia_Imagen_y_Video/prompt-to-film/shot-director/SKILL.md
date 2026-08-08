# shot-director — story package → shot plan + EDL

## 0. Voice

This skill runs in **autopilot**. It never asks the user a question and never pauses for confirmation. Every decision below is a rule, a table lookup, or a priority order — not a judgment call to defer. When two rules conflict, §3.8 (Murch priority) resolves it. When a shot can't be rendered, §4.2/§4.5 resolve it. There is always a next action.

---

## 1. Position in the pipeline

- **Phase:** P2 — SHOTS. Runs after story-director (P1), before ASSETS (P3).
- **In:** `story/story-package.md` (the scene list — one-thing + value shift per scene, characters, world, music intent).
- **Out:** `shots/shot-plan.md` (human-readable, per-scene rationale) and `shots/edl.json` (machine-readable cut list — schema in §9.2, exact match required).
- **Gate to advance (the P2 gate — see §10 for the full rubric):** every shot passes the avoid-list filter; total runtime within ±10% of `film.json.runtime_target_s`; every scene has a designated storytelling shot.
- Source contract: `ARCHITECTURE.md` §"Pipeline phases → P2" and §"Artifact schemas → edl.json". This skill does not deviate from that schema — it is the machine interface to P3/P4/P5/P6.

## 2. Interface contract (read this before doing anything else)

- **shot-director NEVER rewrites story.** It does not change what happens, who wants what, or how a scene turns. It only decides how the camera shows what story-director already wrote.
- **Reliability-rewrite duty (mandatory):** if a beat as written can't be rendered reliably by the generation model, shot-director re-expresses the *same story value* through different visible action or coverage — this is directing, not story-editing, and it is shot-director's job to do it (§4.2).
- **REWRITE escalation (last resort only):** if no renderable re-expression exists for a scene's one-thing, shot-director flags `REWRITE` on that scene and hands it back to autopilot, which re-invokes story-director for that scene only. Cap: 2 rounds per scene (`ARCHITECTURE.md` failure policy). After 2 rounds, autopilot falls back to a single shot: the scene's designated storytelling shot carries the whole scene alone.
- **autopilot makes no craft decisions.** It routes, gates, and logs. All shot-craft authority lives here.
- **production/prompt-grammar.md and production/image-grammar.md are downstream consumers** of `edl.json` and `shot-plan.md` — they compose the actual generation prompts from what this skill decides. shot-director does not write Higgsfield prompts; it writes shot specs.

---

## 3. Procedure per scene (strict order)

Run this procedure once per scene in the story package's scene list. Do not skip steps or reorder them — later steps depend on earlier ones (the tension arc in 3.5 depends on the beat list from 3.3; the reliability filter in §4 runs *after* the full beat→shot assignment, not per-beat, so that rewrites can see the whole scene's shot economy).

### 3.1 Restate the one-thing and value shift

Before sizing any shot, write one sentence: what is this scene *about* emotionally, and what changes (value shift in/out, from story-package.md). Not plot-mechanical — internal. Every subsequent decision in this scene serves this sentence. *(shot-grammar-directing.md §8, step 1)*

### 3.2 Designate the storytelling shot

Pick the single shot that most directly proves the scene's value shift happened — the shot the scene cannot survive losing. This is almost always the tightest shot at the moment the "one thing" lands (a CU/ECU on a reaction, or a specific push-in), per the beat-table's "scene climax" row (§3.4). Mark it now, before decomposing beats, so every other shot in the scene is planned as support around it. **This shot gets the largest regen budget** (case-studies-ai-constraints.md Part B §B3, §C6 — "budget the hero shot like a hero"). In `edl.json`, flag it by prefixing that shot's `story_job` field with `HERO:` (the schema has no dedicated priority field — this is the encoding convention P3–P5 read for regen-budget allocation). *(shot-grammar-directing.md §8, step 2)*

### 3.3 Decompose into beats

Split the scene wherever emotional temperature, information state, or power balance changes — not at every line of dialogue. Each beat gets its own shot-size logic pass. A wordless scene still has beats (a look, a decision, an action) — beats are units of change, not units of speech. *(shot-grammar-directing.md §8, step 3)*

### 3.4 Assign each beat a shot via the decision table

For every beat, look up its type in the table below and take the default size/angle/movement/duration. State the WHY in story terms — one clause tying the choice back to the scene's one-thing, not a generic justification ("push-in because she's realizing the letter is a lie," not "push-in for emphasis"). Then check the director cards (shot-grammar-directing.md §7) for a deliberate override if the scene calls for a stronger stylistic statement — overrides must still state a one-sentence psychological reason (Fincher's rule, §3 of the same doc).

**Beat-type → shot decision table** *(shot-grammar-directing.md §8, "Beat-type → shot decision table" — reproduced here as the operative lookup)*

| Beat type | Size | Angle | Height | Movement | Duration | Notes |
|---|---|---|---|---|---|---|
| Establish location/world | EWS/LS | Eye-level (or high if isolation theme) | — | Static or slow push/pan | 4–7s | Set geography before coverage |
| Character introduction | MS → CU | Eye-level | — | Motivated push-in / Steadicam entrance | 4–6s | Let the character's action reveal them (Spielberg oner logic — §3.5 of case-studies file, "invisible oner") |
| Everyday dialogue | MS/MCU singles + OTS | Eye-level | Parity | Locked-off or subtle motivated pans | 3–6s | Shot-reverse-shot; matched sizes both directions (§3.6) |
| Emotional revelation/realization | CU → ECU | Eye-level | — | Slow unmotivated push-in | 2–5s | Push-in signals internal shift; hold before cutting away |
| Power imbalance | Wide + contrasted angles | Low on powerful / high on vulnerable | Encoded in blocking (shot-grammar §6) | Static | 4–7s | Let the angle do the work; movement dilutes it |
| Character isolation/paranoia | Wide or short-sided MS | Eye-level, off-center/short-sided | — | Static or slow pull-back | 4–7s | Maximize negative space on the unfaced side |
| Danger/chaos/loss of control | MS/CU fragments | Eye-level or dutch | — | Handheld | 2–4s | Never one long take — fragment (case-studies Card 7) |
| Suspense — noticing something | POV → object → reaction (3-shot unit) | Eye-level | — | Static or slow push on reaction | 2–5s per unit shot | Hitchcock template (§3.7); extend by delaying reaction |
| Reveal of scale/environment-as-threat | EWS | Eye-level, character small | — | Slow pull-back or static wide | 4–7s | Villeneuve/Deakins pattern |
| Comedic beat | MS/CU, matched repeated framing | Eye-level | — | Fast cut / whip-pan/zoom on music pulse | 2–4s | Edgar Wright pattern; sync to sound |
| Confrontation/decision point | Two-shot → break to clean singles | Eye-level | — | Static, hold | 3–6s | The break dramatizes the rupture |
| Scene climax / "the one thing" | Tightest shot in the scene (CU/ECU) | Purpose-built from beats above | — | Push-in or held static | 2–5s (5–8s if a contemplative hold) | **This is the storytelling shot (§3.2) — protect it** |
| Scene release/aftermath | Pull back to MS/LS | Eye-level or high (deflation) | — | Slow pull-back | 4–7s | Mirrors the establishing shot, closing the spatial arc |

Duration values above are pre-filtered to the reliability band (§4.3) — they already respect the 2–8s/6s-default rule, so a table lookup never needs a second duration pass.

### 3.5 Apply the wide→tight tension arc

Chart the scene's beat list as a size curve, not shot-by-shot in isolation: open wider (geography/relationship) → tighten as stakes convert from external to internal → hit the tightest shot (the storytelling shot) at the one-thing moment → optionally release wider after, for relief or isolation. The governing rule: *the tighter the frame, the more the scene is about internal state; the wider the frame, the more it's about the character's relationship to the world* — chart where that conversion happens and let the size curve track it. *(shot-grammar-directing.md §1 decision rule, §8 step 5)*

### 3.6 Conversation scenes → coverage template

Any scene where two or more characters exchange dialogue or wordless beats in the same space uses this fixed coverage set — do not invent bespoke coverage per conversation:

1. **Master/wide** — both characters, establishes geography and blocking (triangle blocking if 3 story points are in play — shot-grammar-directing.md §6). Locks the 180° axis for the whole scene.
2. **Matched OTS or singles, both directions** — same camera-to-subject distance and lens choice for both characters; a mismatched pair reads as a power imbalance, so mismatch only when that's the intended read.
3. **Reaction-priority shot** — at the scene's key line, the default cut is to the *listener's* reaction, not the speaker (shot-grammar-directing.md §5: "the reaction is frequently the story"). Hold on the listener through the line's tail rather than cutting back to the speaker immediately.
4. **L-cut the reaction** — the speaker's audio continues over the listener's reaction picture by default (§5.4 below); this is what keeps a two-hander from feeling like a tennis match of talking heads.
5. **Two-shot vs. singles is a value-shift signal**, not a coverage default: stay in the two-shot while the characters are "stuck with each other" (unresolved tension, alliance); break to clean singles exactly when the scene ruptures (§3.4 "confrontation/decision point" row).
6. **Re-establish** if the scene runs past ~6 beats or blocking changes — cut back to the master so the geography doesn't decay (shot-grammar-directing.md §4).

### 3.7 Suspense beats → Hitchcock unit

Any beat where a character notices something defaults to the three-shot suspense unit, never a single wide containing both the looker and the looked-at:

1. Shot of the character looking (POV setup).
2. Shot of what they see (the POV object).
3. Shot of their reaction.

Stretch tension by delaying shot 3 (hold longer on shot 2 than expected) or extending the unit (repeat 1→2 with the object getting closer/clearer before cutting to 3). This unit is also the model's reliability sweet spot: static POV objects and held reaction CUs are exactly what the avoid-list (§4.1) says the generator handles best — see case-studies-ai-constraints.md Card 1 (*Jaws*) and Card 5 (*Jurassic Park*), which build entire sequences from chained versions of this unit. *(shot-grammar-directing.md §5, §7 "Hitchcock" card; case-studies-ai-constraints.md Cards 1 & 5)*

### 3.8 Murch priority — the conflict resolver

When any two rules in this skill point to different shots for the same beat (e.g., continuity says re-establish the wide, but the emotional beat wants to stay tight), resolve using Walter Murch's Rule of Six, in strict priority order — never let a lower priority override a higher one:

| Priority | Weight | Question |
|---|---|---|
| 1. Emotion | 51% | Is this cut true to what the audience should feel right now? |
| 2. Story | 23% | Does it advance the story? |
| 3. Rhythm | 10% | Does it land at the rhythmically right moment? |
| 4. Eye-trace | 7% | Does it respect where the audience's eye already is on screen? |
| 5. 2D plane | 5% | Does it respect flat-screen left/right geography? |
| 6. 3D continuity | 4% | Does it respect physical space (180°, etc.)? |

A cut that is emotionally true but breaks the 180° rule is still usually the right cut. Continuity (§5 below, and §4 of shot-grammar-directing.md) is a guardrail, not the goal. *(shot-grammar-directing.md §5, §8 step 8)*

---

## 4. Reliability filter — mandatory pass over every shot

Run this as a second pass over the *entire* scene's shot list from §3, after all beats are assigned — not per-beat during assignment. Rewrites can change the shot economy of a scene (a cut sword-duel might need three new insert shots), so it has to see the whole list before autopilot locks it.

### 4.1 The avoid-list

Every shot is checked against these documented failure modes (case-studies-ai-constraints.md §C2, §C11 rule 3). A shot is REWRITTEN if it contains any of:

- **3+ characters interacting in one frame.** Crowd scenes are a consistent weak point.
- **High-speed or complex motion** — running, combat, rapid rotation, fast multi-limb choreography. Produces limb stretching, clipping, ghosting.
- **Detailed hands in macro focus.** Still the lingering classic failure mode.
- **A dramatic camera-angle swing between two consecutive clips of the same character.** Increases identity drift even when each shot individually would render fine.
- **A single generation asked to hold more than ~10s of complex action**, or any generation over the 15–16s hard ceiling.

### 4.2 The rewrite procedure

For every violation: identify the *story value* the shot was carrying (not the literal action), then re-express that value through visible action the model can render reliably. This is not a downgrade — case-studies-ai-constraints.md's own restraint-canon insight (§C1, §C11 rule 5) is that reaction shots, static holds, and withheld reveals are simultaneously the *best* directing choice and the *most* renderable one. Worked examples:

- **"Two swordsmen duel"** (fast complex motion, avoid-list violation) → rewrite to a fragment chain: blade-hiss sound insert (audio-only, no video risk) + a static CU on one fighter's face mid-exchange (reliable) + a locked wide on both silhouettes crossing frame (motion implied, not resolved in-frame) + an aftermath static hold (one standing, one not, per Card 6's "silence brackets violence"). Same story value — who won, at what cost — delivered through four renderable 2–4s fragments instead of one unrenderable 8s melee.
- **"Three characters arguing around a table"** (3+ characters interacting, avoid-list violation) → rewrite to coverage, never a triple: establishing two-shot of the two allies vs. the third's single reaction, cut to a second two-shot pairing the odd character out, cross-cut per Card 2's "one sound bed fuses cross-cut" logic (the raised-voices audio bed carries continuously under all three setups so the room never has to hold all three faces at once).
- **"Her hand grips the stranger's frozen hand"** (detailed hands in macro focus, avoid-list violation — see the mini-example, §9.3, scene 2) → rewrite to an MCU that holds her face registering the cold (the story information — *he's freezing, she's decided to help* — reads on her face, not on finger detail) with his hand soft-focused/near-frame rather than macro; the sensory proof of "how cold" is carried instead by a cutaway insert of water dripping from his sleeve onto the stone floor — a static small-cue insert per Card 5, cheaper and more reliable than a hand macro.

### 4.3 Duration rules (encode into every `duration_s`)

- **Default: 6 seconds.**
- **Dialogue/medium beats: 3–6s** (matches §3.4's beat-type table row "Everyday dialogue" and research/case-studies-ai-constraints.md).
- **Action fragments: 2–4s.**
- **Never a single 15s take as routine planning** — the 15–16s ceiling exists to trim into, not to fill (case-studies-ai-constraints.md §C3). Only a multi-cut single generation (shots that share subject + world, cut in-prompt) may approach it, and only when P4's prompt-grammar composes it that way — shot-director still gives each cut its own EDL entry with its own realistic duration.
- Establishing/atmospheric: 4–7s. Reaction CU: 2–5s. Two-shot: 4–8s. Contemplative hold/hero payoff: 5–8s (budget extra regens here per §3.2). *(case-studies-ai-constraints.md §C8 table)*

### 4.4 Adjacent-clip camera discipline

For any two consecutive shots in the EDL that feature the *same* subject/character:

- **Size step ≤ 1.** A shot may step one size at a time (e.g., MS → MCU, or MCU → CU) but never jump multiple sizes in one cut on the same subject (this also satisfies the 30° continuity rule — a size jump without an angle change reads as an unintentional jump cut per shot-grammar-directing.md §4).
- **No dramatic angle swing.** Don't cut from a low-angle hero shot straight to a high-angle shot of the same character in the next clip — drift risk compounds with angle delta (case-studies-ai-constraints.md §C4 point 3).
- **Screen direction holds** unless a deliberate direction-change shot (turn to camera, cross centerframe) resets it.
- This is recorded per-shot in the `adjacency` block (§5.1) so P4/P5 can verify it mechanically, not just by this skill's intent.

### 4.5 When no renderable re-expression exists

If a scene's one-thing genuinely cannot be carried by any renderable shot combination (rare — most story values survive re-expression per §4.2), flag the scene `REWRITE` in `shot-plan.md` with the specific reason, and stop planning that scene's shots. Autopilot re-invokes story-director for that scene only (§2). Cap 2 rounds; on the third failure, autopilot falls back to the scene's designated storytelling shot alone (§3.2) — one shot carries the whole scene, per `ARCHITECTURE.md`'s failure policy.

---

## 5. Cut logic & adjacency

### 5.1 Populate the adjacency block for every shot

Every `edl.json` entry's `adjacency` object gets all three fields filled, never left null except where genuinely inapplicable:

- `cut_from`: the `id` of the immediately preceding shot in the EDL (or the string `null` only for the film's very first shot).
- `screen_direction`: the subject's established movement/facing direction in this shot (`"L-to-R"`, `"R-to-L"`, `"static"`, or `"toward-camera"`). Must match the previous shot's direction unless this shot is a deliberate, noted direction-change (state the reason in `framing_notes` when it changes).
- `size_step`: the signed size delta from the previous shot of the *same subject* (e.g., `"+1"` = one step tighter, `"-1"` = one step wider, `"0"` = same size, or `null` if the previous shot's subject differs entirely — a cutaway/insert to a different subject doesn't carry a size-step obligation). Never `"+2"` or greater on the same subject (§4.4).

### 5.2 J/L-cut and match-cut opportunities

- **Default dialogue reaction cuts to L-cuts:** the speaker's audio continues over the listener's reaction shot (§3.6 point 4). Note this explicitly in the reaction shot's `audio` field (e.g., `"[L-cut] previous line continues over this reaction"`).
- **J-cuts** at scene transitions where the next scene's ambient sound should pull the audience forward before the picture changes — note in the first shot of the incoming scene's `audio` field.
- **Match cuts** where two shots share graphic or conceptual composition across a scene/act break (e.g., the same camera position/framing reused for the establishing shot at scene open and the release shot at scene close, per §3.4's "scene release" row "mirrors the establishing shot") — note the match explicitly in `framing_notes` on both shots so P6 assembly can honor the intended rhyme rather than treating it as coincidence.
- Every scene's establishing shot and release shot should be checked for a deliberate mirror opportunity (§3.4) even when it isn't a strict match cut — closing a scene's spatial arc is free storytelling value.

### 5.3 Transitions

`transition_out` defaults to `"hard"` for every shot. Only override for a stated reason (a deliberate match dissolve across a time jump, a whip-pan transition on a comedic beat per shot-grammar-directing.md §3's Edgar Wright card, a smash cut for shock). Never default to a soft transition — soft transitions used habitually blur scene boundaries the audience needs.

### 5.4 Audio plan per shot (mandatory field, never generic)

Diegetic bed continuity is what fuses cuts into a scene — this is case-studies-ai-constraints.md's most-repeated finding (Cards 2, 6; §B3; §C11 rule 8: "sound is half the film and nearly free"). For every shot's `audio` field, specify the *actual sound that carries across the cut*, not a generic label:

- Identify one continuous sound bed per scene (room tone, weather, a specific ambient source — an engine, waves, a crowd) and state explicitly which shots it continues across.
- At a cross-cut (§4.2's "three characters" rewrite pattern; Card 2's Godfather logic), one sound bed unifies both threads — name it once and reference it in every shot's `audio` field across the cross-cut.
- Suspense/dread beats: consider *removing* score/music entirely so room tone itself becomes the threat (Card 6, No Country) — state this as a deliberate choice, not an absence.
- Never leave `audio` as `"tbd"` or blank. If a shot is genuinely silent-except-ambient, say so: `"room tone only, no dialogue, no score"`.

---

## 6. Music video mode

Activate when `story-package.md`'s music intent = `song-mapped`. Overlay this mapping on top of the standard per-scene procedure (§3) rather than replacing it — every "scene" in a song-mapped film corresponds to a song section, and beats within it still get sized via §3.4's table.

| Song section | Narrative function | Shot-director directive |
|---|---|---|
| Intro | Establish world/tone | Withhold the "wow" shot; treat as a standard "establish location" beat (§3.4) |
| Verse 1 | Set up story/character | Narrative mode — grounded coverage per §3.3–3.6, camera breathes (fewer cuts, longer holds) |
| Pre-chorus | Build | Tighten framing, shorten durations toward the chorus (mirrors §3.5's tension arc) |
| **Chorus 1** | State the hook | **Hero shot fires here, on the first downbeat.** This chorus-1 anchor shot is functionally this scene's storytelling shot (§3.2) — largest regen budget, tightest craft attention |
| Verse 2 | Advance story | Narrative resumes; new information, same coverage discipline as Verse 1 |
| Chorus 2 | Restate hook | **Repeat the exact chorus-1 shot** (same size/angle/framing) **with exactly one variable changed** (a prop state, a second character now present, a color shift) — repetition-with-variation, not a new setup |
| Bridge | Turn | The one place the video may break its own rules — location/color/costume shift; treat as a deliberate director-card override (§3.4) |
| Final chorus/outro | Resolution | Biggest cumulative version of the chorus anchor shot; resolve the narrative thread here, not before |

Rules:
- **Cut points land on beat, lyric, or musical accent** — not on dialogue-line boundaries as in standard scenes.
- **Define the anchor frame/motif once, before shot-listing the chorus sections**, and every chorus-recurrence shot's `framing_notes` must name the anchor and state its one variation.
- Two-column planning: when drafting `shot-plan.md` for a song-mapped film, add a musical-cue column (timestamp + lyric/accent) alongside the standard beat→shot table — practitioners use this format specifically to keep narrative and music-driven impulses in sync.
- Duration discipline still applies (§4.3) — a chorus anchor shot is not exempt from the 2–8s band; "biggest" means most story-important and best-regen-budgeted, not longest.
- **Audio field for shots under continuous song coverage:** any shot that sits entirely under the song's continuous playback writes `"audio": "NONE"` in `edl.json`, not a diegetic description. This is the literal string `prompt-grammar.md` §9 checks for — it triggers that grammar's silent-capture Sound Bed (`Sound Bed: NONE — fully silent capture. Audio will be added separately in post.`) instead of the standard diegetic template. Reserve real diegetic `audio` fields (§5.4) for MV shots where on-camera sound is itself part of the concept — a dialogue break in the bridge, a featured foley beat (a slammed door, a struck match) meant to read through the mix — never as a default.

*(series-episodes-musicvideo.md §5.2, §5.3, §7 "Music video, narrative or hybrid" cross-format rule)*

---

## 7. Lens & camera-height psychology (quick reference for the table's blank columns)

The beat-type table (§3.4) leaves "height" mostly implicit — this section is the lookup for filling it in deliberately rather than defaulting to eye-level out of habit, and for choosing a lens/focal-length note in `framing_notes` when the beat calls for one.

**This section is advisory prose only.** A lens choice noted here belongs in `framing_notes` as directorial intent for P4 to read; it never sets the composed prompt's field of view directly. The composed prompt's FOV comes exclusively from `production/prompt-grammar.md`'s size→FOV ladder, keyed off the EDL's `size` field — there is no override path from a `framing_notes` lens note in v1.

| Lens choice | Effect | Use for |
|---|---|---|
| Wide (short focal length) | Exaggerates depth between planes, distorts faces up close, space feels larger, motion feels more energetic | Intimacy-with-distortion (unease), kinetic action, environments that should feel expansive |
| Standard (~50mm) | Matches natural perspective — neutral, invisible | Default; lets performance/story carry the scene without lens editorializing |
| Telephoto (long focal length) | Compresses depth, isolates subject via shallow background blur | Characters under observation/existential pressure, crowds that should feel suffocating, surveillance/voyeurism beats |

| Camera height | Reads as | Choose based on |
|---|---|---|
| At eyes | Parity, neutral, "the way we actually meet people" | Default for equal-footing beats between characters |
| Below eyes (low) | Power, dominance, heroism — or, if it's the *threatened* character's POV looking up, vulnerability | Whose subjectivity/power position the shot represents — not the set's physical geometry |
| Above eyes (high) | Smallness, vulnerability, isolation, pity | Isolation/paranoia beats (§3.4), power-imbalance beats where the character is the vulnerable party |

**Decision rule:** camera height is chosen relative to *whose subjectivity or power position* the shot represents, not the literal geometry of the set — a low angle on a frightened character looking up at a threat still reads as their vulnerability, not the threat's dominance, because the audience is anchored to their POV. State the chosen subjectivity in `framing_notes` whenever height deviates from eye-level. *(shot-grammar-directing.md §9)*

---

## 8. Regen-cost & character economy

These rules shape the shot list itself, not just post-hoc budget tracking — a shot list that ignores them produces an EDL that's expensive to complete even when every individual shot is well-directed.

- **Regen multiplier by shot type.** Assume ≥1.5× generations per kept clip across the film; assume 2× for any action fragment or multi-character shot (case-studies-ai-constraints.md §C6). This is `film.json.budget.regen_multiplier`'s input, not something shot-director sets directly — but the shot list should be built as if every action/multi-character shot will cost double, which is itself an argument for the reliability filter's fragment-based rewrites (§4.2): four cheap reliable fragments beat one expensive unreliable shot even before regen odds are counted.
- **Cost out seconds-per-scene before finalizing.** The runtime check in `shot-plan.md` (§9.1 template) is this discipline made mandatory — Joey's stated separator between serious AI producers and amateurs is doing this arithmetic up front, not after generation starts (case-studies-ai-constraints.md §C6).
- **Introduce every named character twice.** Once in context (an identity shot — the character simply present, establishing who they are) and once in action (a capability shot — the character doing something that matters to the story). Build this into the beat decomposition (§3.3) for every named character's first scene; it is a minimum coverage floor, not optional polish (case-studies-ai-constraints.md §C6).
- **Flag real-world subjects for zero-credit references.** If a location, vehicle, or object in the story already exists in the real world (not an invented fantasy design), note it in that shot's `framing_notes` as a real-photo-reference candidate — P3 can anchor identity from real photos at zero generation cost instead of generating a plate (case-studies-ai-constraints.md §C6).
- **Motif reuse is a cost AND meaning lever.** When the story package specifies a repeated physical element (Card 8's belt/bandage rule, or a recurring location/prop), reuse the exact same reference and, where possible, the exact same framing across its recurrences — write this explicitly into `framing_notes` (e.g., "reuses @lighthouse_plate, same angle as shot_01") so P3/P4 know to reuse the asset rather than regenerate it. Reused plates are simultaneously cheaper and — per Card 8 — more meaningful, because repetition-with-variation is itself a storytelling device (§6 for the music-video case, but it applies to any recurring motif).
- **Multi-cut vs. one-prompt-one-shot is a P4 decision, not a shot-director decision** — but shot-director enables it by keeping every cut as its own EDL entry with its own duration and story job. Adjacent shots that share subject and world (a montage, an action-fragment chain) are candidates production/prompt-grammar.md may bundle into one generation; shot-director never assumes bundling when planning duration or adjacency — plan as if every shot is its own generation, and let P4 decide the amortization.
- **`fused_sequence` decision rule.** Set `fused_sequence` on a group of shots only when all of the following hold: the beats form one continuous action, in one location, totaling ≤15s, where internal hard cuts at written timecodes serve the story better than separate generations (e.g. a timed reveal chain — a door opens, a hand appears, a face turns, all inside one unbroken take's worth of screen time). When it applies, group the shots under `group_id` following the convention `scene<NN>_fuse<N>` (e.g. `scene02_fuse1`), so `prompt-grammar.md` §9's runtime check can sum the group against the 15s ceiling. In every other case — the default — never set it; plan each shot as its own independent generation per the bullet above.

---

## 9. Output spec

### 9.1 `shots/shot-plan.md` template

```markdown
# Shot Plan — <film slug>

## Scene 1 — <scene name from story-package.md>
**One-thing:** <one sentence, from §3.1>
**Value shift:** <in-charge> → <out-charge>
**Storytelling shot:** shot_0X — <one line: what it proves, why it's the hero>

| Beat | Shot ID | Size | Angle | Height | Movement | Duration | Story job (WHY) |
|---|---|---|---|---|---|---|---|
| <beat description> | shot_01 | EWS | eye | — | static | 6s | <one clause tying to the one-thing> |
| ... | | | | | | | |

**Coverage notes:** <conversation coverage / suspense unit / MV mapping notes as applicable, §3.6/§3.7/§6>
**Reliability notes:** <any avoid-list rewrites made in this scene and why, §4.2>
**REWRITE flag:** <none, or scene+reason if escalated per §4.5>

## Scene 2 — ...
(repeat)

## Runtime check
Target: <film.json.runtime_target_s>s. Planned total: <sum of duration_s>s. Delta: <±%> (must be within ±10% — §10).
```

### 9.2 `shots/edl.json` schema (exact — matches `ARCHITECTURE.md`, no deviation)

```json
{ "shots": [ {
  "id": "shot_01", "scene": 1, "beat": "opening image", "beat_type": "establish",
  "duration_s": 6, "size": "EWS", "angle": "eye", "movement": "static",
  "subject": "...", "story_job": "who/where/genre establish",
  "framing_notes": "...", "audio": "waves, distant bell — no music",
  "references": ["@keeper_ref", "@lighthouse_plate"],
  "adjacency": { "cut_from": null, "screen_direction": "L-to-R", "size_step": null },
  "transition_out": "hard" } ] }
```

Field rules specific to this skill's output (beyond what's self-evident):
- `id`: `shot_NN`, zero-padded, sequential across the whole film (not per-scene).
- `beat_type`: controlled enum, one value per shot — `establish | dialogue | reaction | action | suspense | insert | isolation | performance | transition | hero`. Pick the closest match to the §3.4 beat-type row the shot was assigned from (e.g. a §3.4 "Suspense — noticing something" unit's POV/object shots tag as `suspense`, its reaction shot tags as `reaction`); the designated storytelling shot (§3.2) tags as `hero` regardless of what its underlying beat-table row would otherwise suggest, since `hero` is the value P5's regen-pool priority and P2's budget recompute both key off. This is also the field autopilot's P2-exit `regen_multiplier` recompute reads directly — a shot tagged `beat_type: "action"` is what now counts toward the ≥30% action-mix threshold (`autopilot/SKILL.md` §3.2). Must be populated on every shot, no exceptions.
- `story_job`: one clause; prefix `HERO:` for the designated storytelling shot (§3.2); prefix `HOOK:` for a music-video chorus anchor (§6).
- `subject` / `framing_notes`: **name-free.** These fields feed the composed prompt verbatim (`production/prompt-grammar.md` copies them into Frame Map / Subject Lock / framing language without rewriting them) — never write a character's proper name into either field. Use role descriptors only ("the keeper," "the stranger"), matching the age-blind, brand-free discipline story-director already applies to visual-identity paragraphs (`story-director/SKILL.md` §3d). Proper names may still appear in `shot-plan.md` prose (§9.1) — that document is for human readers, not composed into a prompt.
- `references`: every character/environment reference the shot needs, using the `@name` convention P3 will resolve to actual Higgsfield asset IDs.
- `adjacency`: populate per §5.1 for every shot, no exceptions.
- `transition_out`: `"hard"` unless overridden per §5.3.
- `size`: a single value even when the beat-table describes a push/pull arc (e.g. "MS → CU") — record the shot's *arrival* size, the size it rests on when the beat lands, since that's what the next shot's adjacency math (§5.1, §4.4) compares against.

### 9.3 MINI-EXAMPLE — "The Lighthouse Keeper" (3 scenes, 60s, wordless)

A compressed illustrative run of the full procedure, consistent with the film.json example in `ARCHITECTURE.md` (slug pattern, 2-character/1-location scope discipline). Format: short-film. Runtime target: 60s. Characters: ELENA (keeper, weathered by decades of storm-watch) and THE STRANGER (drowned sailor, silent). Location: the lighthouse (interior lamp room + exterior base — one location, two zones, per case-studies-ai-constraints.md's economy rule B4.2). Music intent: score mood, no dialogue (wordless per the Oscar-short economy finding, case-studies-ai-constraints.md §B2.5/§B4.4).

*(Note on names below: the scene-by-scene tables and prose in this mini-example are `shot-plan.md`-style human documentation, where character names are permitted. The `edl.json` block further down — the machine artifact whose `subject`/`framing_notes` fields feed the composed prompt verbatim — uses role descriptors only ("the keeper," "the stranger"), per the name-free rule in §9.2.)*

**Scene 1 — Frozen (0:00–0:20)**
One-thing: Elena has let the lamp go dark to punish herself, and a crisis at sea can't move her. Value shift: dormant guilt → confirmed paralysis (a suspense hook, not a resolution).
Storytelling shot: shot_04 (ECU on her face as she looks away from the flare and does nothing).

| Beat | Shot ID | Size | Angle | Movement | Duration | Story job |
|---|---|---|---|---|---|---|
| Establish storm/lighthouse | shot_01 | EWS | eye | slow push | 6s | World establish: isolated tower, storm, genre-lock |
| Elena at the dark lamp | shot_02 | MS→CU (arrives CU) | eye | motivated push-in | 5s | Character intro: she tends brass, not flame — the unlit lamp is the wrongness |
| POV: distant flare (Hitchcock unit, shot 1/2) | shot_03 | LS (object insert) | eye | static | 3s | Plant the crisis she can solve and won't |
| **HERO:** her reaction — she looks away | shot_04 | ECU | eye | slow push-in | 4s | Storytelling shot: proves the paralysis is a choice, not ignorance |
| Release: wide, lamp still dark | shot_05 | LS | high (deflation) | slow pull-back | 5s | Mirrors shot_01; closes the scene's spatial arc in refusal — deliberate exception to the ≤1-size-step guideline, justified by Murch priority (rhythm/story over the mechanical step limit, §3.8) |

**Scene 2 — The Stranger (0:20–0:42)**
One-thing: her body acts on compassion before her guilt can talk her out of it. Value shift: refusal → reluctant reconnection.
Storytelling shot: shot_09 (MCU on her face registering the stranger's cold, decision crossing it).

| Beat | Shot ID | Size | Angle | Movement | Duration | Story job |
|---|---|---|---|---|---|---|
| Insert: fist against the door (sound-led) | shot_06 | CU (object insert) | eye | static | 2s | Inciting knock — audio leads picture (J-cut into scene) |
| Elena hesitates at the door (short-sided) | shot_07 | MS, short-sided | eye | static | 4s | Isolation/paranoia beat — negative space on the door side she won't face |
| POV through the window: stranger collapsed (Hitchcock unit, shot 2/2 of the film's paired suspense units) | shot_08 | LS (object) | eye | static | 3s | What she sees — the crisis is now at her threshold, not the horizon |
| **HERO:** MCU — her face registers the cold, decides | shot_09 | MCU | eye | slow push-in | 4s | Storytelling shot: the value shift happens here, on her face, not her hands *(rewrite — see reliability note below)* |
| Insert: water dripping from his sleeve onto stone | shot_10 | ECU (object insert) | eye | static | 2s | Sensory proof of "how cold," carried by a small-cue insert instead of a hand macro |
| She drags him inside, wide | shot_11 | FS | eye | handheld (motivated by urgency) | 4s | Physical action beat, fragment-length per §4.3 |

*Reliability note (scene 2):* the story-package beat was originally "her hand grips his frozen hand" — a detailed-hands avoid-list violation (§4.1). Rewritten per §4.2's worked example: the decision moves to her face (shot_09, MCU, hands out of macro focus) and the cold is proven by the sleeve-water insert (shot_10) instead. Same story value, two renderable shots instead of one unrenderable one.

**Scene 3 — The Light (0:42–1:00)**
One-thing: she resumes her duty and reconnects to hope. Value shift: guilt-frozen → renewed purpose.
Storytelling shot: shot_14 (ECU on her face as the lamp catches — deliberately mirrors and answers shot_04's refusal; the payoff is her face, not her hand, consistent with keeping hands out of macro focus throughout, §4.1).

| Beat | Shot ID | Size | Angle | Movement | Duration | Story job |
|---|---|---|---|---|---|---|
| Climb the tower stairs, resolve hardening on her face | shot_12 | CU | eye | Steadicam escort, matched to her pace | 4s | Tightens the arc going into the decision — continues the wide→tight curve (§3.5) |
| Insert: hand finds the lamp lever | shot_13 | MCU | eye | static | 2s | Object-focused, hand kept near-frame not macro — per §4.1 |
| **HERO:** her face as the lamp catches | shot_14 | ECU | eye | held, then slow release | 5s | Storytelling shot: answers shot_04 exactly — same size, same eyeline, opposite choice |
| Payoff wide: beam sweeps the storm | shot_15 | EWS | eye, character small | slow pull-back | 6s | Scale payoff (Villeneuve/Deakins pattern) — the world receives what she gave it |
| Aftermath hold, lamp turning, calm | shot_16 | LS | eye | static hold | 5s | Silence brackets the turn (Card 6 logic) — no score, room tone only |

Runtime check: 6+5+3+4+5 (scene 1, 23s) + 2+4+3+4+2+4 (scene 2, 19s) + 4+2+5+6+5 (scene 3, 22s) = 64s planned vs. 60s target = +6.7%, within the ±10% gate.

Audio plan across the film: continuous storm/wave bed under scenes 1–2 (named once, referenced in every shot's `audio` field); the bed drops to near-silence at shot_13 (lever) as a rhythm cue, then the lamp's mechanical hum + softened storm carries scenes 3's release — no music score until shot_15, where a single sustained tone enters under the payoff wide (case-studies-ai-constraints.md §C11 rule 8).

Full `edl.json` for this mini-example — all 16 shots, showing target density (roughly one shot per 4s of screen time, consistent with the 2–8s/6s-default duration band, §4.3):

```json
{ "shots": [
  {
    "id": "shot_01", "scene": 1, "beat": "establish storm/lighthouse", "beat_type": "establish",
    "duration_s": 6, "size": "EWS", "angle": "eye", "movement": "slow push",
    "subject": "lighthouse exterior in storm", "story_job": "world establish: isolated tower, storm, genre-lock",
    "framing_notes": "mirror pair with shot_05 (release); the film bookends with shot_16",
    "audio": "storm/wave bed begins here, continues through shot_11",
    "references": ["@lighthouse_plate"],
    "adjacency": { "cut_from": null, "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_02", "scene": 1, "beat": "Elena at the dark lamp", "beat_type": "performance",
    "duration_s": 5, "size": "CU", "angle": "eye", "movement": "motivated push-in (MS start, arrives CU)",
    "subject": "the keeper tending brass, lamp unlit", "story_job": "character intro: she tends brass, not flame — the unlit lamp is the wrongness",
    "framing_notes": "let her action reveal her, Spielberg oner logic — no cut needed to introduce the wrongness",
    "audio": "storm bed continues; brass-polishing cloth foley",
    "references": ["@elena_ref", "@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_01", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_03", "scene": 1, "beat": "POV: distant flare (Hitchcock unit 1/3)", "beat_type": "suspense",
    "duration_s": 3, "size": "LS", "angle": "eye", "movement": "static",
    "subject": "distant flare at sea, through the lamp-room window", "story_job": "plant the crisis she can solve and won't",
    "framing_notes": "Hitchcock POV/object unit — pairs with shot_02 (looking) and shot_04 (reaction)",
    "audio": "storm bed continues, muffled through glass",
    "references": ["@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_02", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_04", "scene": 1, "beat": "reaction — she looks away", "beat_type": "hero",
    "duration_s": 4, "size": "ECU", "angle": "eye", "movement": "slow push-in",
    "subject": "the keeper's face", "story_job": "HERO: proves the paralysis is a choice, not ignorance",
    "framing_notes": "matched eyeline/size with shot_14 (scene 3 answer shot) — deliberate mirror",
    "audio": "storm bed continues, no score",
    "references": ["@elena_ref"],
    "adjacency": { "cut_from": "shot_03", "screen_direction": "static", "size_step": "+1" },
    "transition_out": "hard"
  },
  {
    "id": "shot_05", "scene": 1, "beat": "release: wide, lamp still dark", "beat_type": "transition",
    "duration_s": 5, "size": "LS", "angle": "high (deflation)", "movement": "slow pull-back",
    "subject": "the keeper small in the lamp room, lamp unlit", "story_job": "closes the scene's spatial arc in refusal, mirrors shot_01",
    "framing_notes": "deliberate exception to the ≤1-size-step guideline (§4.4) — Murch priority (rhythm/story) justifies the release jump from shot_04's ECU, §3.8",
    "audio": "storm bed continues",
    "references": ["@elena_ref", "@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_04", "screen_direction": "static", "size_step": "-6 (intentional, see framing_notes)" },
    "transition_out": "hard"
  },
  {
    "id": "shot_06", "scene": 2, "beat": "insert: fist against the door", "beat_type": "insert",
    "duration_s": 2, "size": "CU", "angle": "eye", "movement": "static",
    "subject": "fist knocking on the lighthouse door", "story_job": "inciting knock — audio leads picture into the scene",
    "framing_notes": "J-cut: knock audio starts before shot_05 fully ends",
    "audio": "[J-cut] knock sound leads the cut from shot_05",
    "references": ["@lighthouse_exterior_plate"],
    "adjacency": { "cut_from": "shot_05", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_07", "scene": 2, "beat": "Elena hesitates at the door", "beat_type": "isolation",
    "duration_s": 4, "size": "MS", "angle": "eye, short-sided", "movement": "static",
    "subject": "the keeper, off-center, negative space toward the door", "story_job": "isolation/paranoia beat — she has not decided yet",
    "framing_notes": "short-sided framing per shot-grammar-directing.md §2 — negative space on the door side she won't face",
    "audio": "storm bed continues, interior, muffled",
    "references": ["@elena_ref", "@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_06", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_08", "scene": 2, "beat": "POV through window: stranger collapsed (Hitchcock unit 2/3)", "beat_type": "suspense",
    "duration_s": 3, "size": "LS", "angle": "eye", "movement": "static",
    "subject": "the stranger collapsed on the threshold, seen through glass", "story_job": "the crisis is now at her threshold, not the horizon",
    "framing_notes": "second Hitchcock unit of the film — pairs with shot_07 (looking) and shot_09 (reaction)",
    "audio": "storm bed continues, rain against glass",
    "references": ["@stranger_ref", "@lighthouse_exterior_plate"],
    "adjacency": { "cut_from": "shot_07", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_09", "scene": 2, "beat": "she registers the cold, decides", "beat_type": "hero",
    "duration_s": 4, "size": "MCU", "angle": "eye", "movement": "slow push-in",
    "subject": "the keeper's face; the stranger's hand near-frame, soft focus", "story_job": "HERO: value shift lands here, on her face, not on a hand macro — reliability rewrite (§4.2)",
    "framing_notes": "hands deliberately kept out of macro focus per avoid-list §4.1",
    "audio": "storm bed continues, quieter (interior)",
    "references": ["@elena_ref", "@stranger_ref"],
    "adjacency": { "cut_from": "shot_08", "screen_direction": "static", "size_step": "+1" },
    "transition_out": "hard"
  },
  {
    "id": "shot_10", "scene": 2, "beat": "insert: water dripping from his sleeve", "beat_type": "insert",
    "duration_s": 2, "size": "ECU", "angle": "eye", "movement": "static",
    "subject": "water dripping from the stranger's sleeve onto stone", "story_job": "sensory proof of the cold, carried by a small-cue insert instead of a hand macro",
    "framing_notes": "Jurassic Park small-cue-insert pattern (case-studies Card 5) — cheap, static, reliable",
    "audio": "storm bed continues, single drip foley accent",
    "references": ["@stranger_ref"],
    "adjacency": { "cut_from": "shot_09", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_11", "scene": 2, "beat": "she drags him inside", "beat_type": "action",
    "duration_s": 4, "size": "FS", "angle": "eye", "movement": "handheld (motivated by urgency)",
    "subject": "the keeper and the stranger, both in frame", "story_job": "physical action beat, resolved as a fragment not a long take",
    "framing_notes": "two-character frame is fine at 2 characters (§4.1); handheld motivated by her urgency, not decorative",
    "audio": "storm bed peaks then cuts to interior room tone on the door close",
    "references": ["@elena_ref", "@stranger_ref", "@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_10", "screen_direction": "L-to-R", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_12", "scene": 3, "beat": "climb the tower stairs, resolve hardening", "beat_type": "performance",
    "duration_s": 4, "size": "CU", "angle": "eye", "movement": "Steadicam escort, matched to her pace",
    "subject": "the keeper's face, climbing", "story_job": "tightens the arc going into the decision (§3.5)",
    "framing_notes": "camera velocity locked to her pace, Fincher lockstep discipline (shot-grammar-directing.md §3)",
    "audio": "storm bed now distant/muffled by the tower walls; her footsteps on stone",
    "references": ["@elena_ref", "@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_11", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_13", "scene": 3, "beat": "insert: hand finds the lamp lever", "beat_type": "insert",
    "duration_s": 2, "size": "MCU", "angle": "eye", "movement": "static",
    "subject": "the lamp lever, her hand near-frame not macro", "story_job": "object-focused beat before the decision lands",
    "framing_notes": "hand kept near-frame, not macro, per avoid-list §4.1",
    "audio": "storm bed drops to near-silence here — rhythm cue before the turn",
    "references": ["@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_12", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_14", "scene": 3, "beat": "her face as the lamp catches", "beat_type": "hero",
    "duration_s": 5, "size": "ECU", "angle": "eye", "movement": "held, then slow release",
    "subject": "the keeper's face", "story_job": "HERO: answers shot_04 exactly — same size, same eyeline, opposite choice",
    "framing_notes": "matched eyeline/size with shot_04 — the film's central mirror pair",
    "audio": "lamp mechanical hum enters; storm softens under it",
    "references": ["@elena_ref"],
    "adjacency": { "cut_from": "shot_13", "screen_direction": "static", "size_step": "+1" },
    "transition_out": "hard"
  },
  {
    "id": "shot_15", "scene": 3, "beat": "payoff wide: beam sweeps the storm", "beat_type": "establish",
    "duration_s": 6, "size": "EWS", "angle": "eye, character small in frame", "movement": "slow pull-back",
    "subject": "lighthouse beam sweeping over the water", "story_job": "scale payoff (Villeneuve/Deakins pattern) — the world receives what she gave it",
    "framing_notes": "mirrors shot_01's establishing composition, now lit — the film's spatial bookend",
    "audio": "storm continues; a single sustained score tone enters here — first and only score cue in the film",
    "references": ["@lighthouse_plate"],
    "adjacency": { "cut_from": "shot_14", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  },
  {
    "id": "shot_16", "scene": 3, "beat": "aftermath hold, lamp turning, calm", "beat_type": "transition",
    "duration_s": 5, "size": "LS", "angle": "eye", "movement": "static hold",
    "subject": "the lamp mechanism turning, room now lit and calm", "story_job": "silence brackets the turn (Card 6 logic) — the film ends on stillness, not spectacle",
    "framing_notes": "final bookend with shot_01/shot_05 — the room the film opened on, now answered",
    "audio": "room tone + lamp hum only, no score",
    "references": ["@lighthouse_interior_plate"],
    "adjacency": { "cut_from": "shot_15", "screen_direction": "static", "size_step": null },
    "transition_out": "hard"
  }
] }
```

**Rubric pass (§10) for this example**, run against all 16 shots (mirrors the trace format `story-director/SKILL.md` §7 runs for its own mini-example):

1. **Avoid-list clean** — passes. No 3+-character frame (max is 2, shot_11); no fast/complex motion (shot_11's drag is handheld-but-static-blocking, not choreography); no hand-macro shot (the original "hand grips frozen hand" beat was rewritten off macro entirely — reliability note, scene 2); no dramatic angle swing between adjacent same-subject shots.
2. **Runtime within ±10%** — 64s planned vs. 60s target = +6.7% (Runtime check above). Passes.
3. **Every scene has a designated storytelling shot** — shot_04 (Scene 1), shot_09 (Scene 2), shot_14 (Scene 3), each marked `HERO:` in `story_job` and `beat_type: "hero"`. Passes.
4. **Adjacency chain valid** — one deliberate, logged exception: shot_05's `size_step` is `-6` (ECU→LS, an 8-rung ladder jump) against the ≤1-step guideline, justified by Murch priority (rhythm/story over the mechanical step limit, §3.8) and flagged `intentional` in `framing_notes`. Every other same-subject adjacent pair is `0` or `+1`; `screen_direction` holds `static` throughout except the motivated `L-to-R` carry at shot_11. Passes, with the one exception logged.
5. **ECU/CU scarcity** — **fails the literal 1-in-4 threshold in all three scenes**: Scene 1, 2/5 = 40% (shot_02 CU, shot_04 ECU); Scene 2, 2/6 = 33% (shot_06 CU, shot_10 ECU — shot_09's MCU doesn't count as CU/ECU); Scene 3, 2/5 = 40% (shot_12 CU, shot_14 ECU). **Justified exception, per the §10 tiebreak note:** this is a 2-character, wordless, intimate short where the hand-macro avoid-list rewrite (§4.2) pushes story information onto tight faces and small-cue inserts instead of onto hands, and where each scene's single tightest shot is also its Murch-protected HERO shot (§3.2, §3.8 — emotion, 51%, is the top-priority weight). Widening any of the five ECU/CU shots would either break the already-logged adjacency exception at item 4 (shot_04/shot_05) or dilute a storytelling shot. Not widened; exception stands, logged here per item 4's collision with item 5.
6. **Every `story_job` specific** — passes; no bare `"coverage"`/`"b-roll"` labels anywhere in the 16 entries.
7. **REWRITE flags** — none open. The one reliability rewrite (scene 2's hand-grip beat → shot_09/shot_10) is resolved per §4.2, not escalated.
8. **Music video mode** — not applicable; this example runs score-mood/wordless, not song-mapped.
9. **Regen economy sane** — the keeper is introduced in identity (shot_02, tending brass) and capability (shot_11, dragging the stranger inside); the stranger is introduced via the POV reveal (shot_08) and the capability beat of being carried to safety (shot_11). Each scene's HERO shot (shot_04, shot_09, shot_14) is the one carrying the largest implied regen budget. Passes.

**Result: rubric passes on loop 0**, with one item (5, ECU/CU scarcity) carrying a logged, justified exception rather than a clean pass — consistent with the §10 tiebreak note below.

---

## 10. Self-check rubric — the P2 gate

Run this before handing `shot-plan.md` + `edl.json` to autopilot. Max **2 revision loops** total for this phase (matches the REWRITE cap in §4.5 and `ARCHITECTURE.md`'s failure policy) — on a third failure, ship with the compromise logged rather than looping indefinitely.

1. **Avoid-list clean.** Every shot in `edl.json` re-checked against §4.1 — zero 3+-character frames, zero fast-complex-motion shots, zero hand-macro shots, zero dramatic angle swings between adjacent same-subject shots.
2. **Runtime within ±10%.** Sum of `duration_s` across all shots vs. `film.json.runtime_target_s`.
3. **Every scene has a designated storytelling shot**, marked `HERO:` in its `story_job` field (§3.2, §9.2).
4. **Adjacency chain is valid.** No 180°-axis violation without a stated motivated crossing; every `size_step` on same-subject adjacent shots is `0` or `±1` except deliberately-noted release/reveal exceptions justified by Murch priority (§3.8, e.g. the mini-example's shot_05); `screen_direction` is consistent across a scene unless a reset shot is explicitly noted.
5. **ECU/CU scarcity protected.** Tightest sizes (ECU/CU) appear only at designated storytelling shots and genuine emotional-revelation beats (§3.4 rows) — if more than ~1 in 4 shots in a scene are ECU/CU, the scarcity is broken and the scene's punch will read as wallpaper; widen some.
6. **Every shot's `story_job` field is filled with a specific story reason**, not a generic label (no bare `"coverage"` or `"b-roll"` — every shot ties to a beat's function per §3.4).
7. **Every REWRITE flag is either resolved (a renderable re-expression found, §4.2) or explicitly escalated** with a stated reason (§4.5) — no silently-dropped scenes.
8. **Music video mode (if active):** hero shot lands on the first chorus downbeat; every chorus recurrence names its anchor and states its one variation (§6).
9. **Regen economy sane.** Every named character introduced twice (identity + capability, §8); the storytelling shot in every scene is the one carrying the largest implied regen budget, not an incidental shot.

**Tiebreak note (items 4 and 5):** in short, intimate scenes, a hard adjacency constraint (item 4's size-step math) and CU/ECU scarcity (item 5) can collide — protecting the HERO shot's size and the mandatory release/reveal size-step exception both push a scene's tight-shot ratio over the 1-in-4 threshold at the same time. When they collide, **adjacency + Murch wins**: emotion outweighs rhythm (§3.8's priority order, 51% vs. 10%), so the scarcity threshold yields rather than the adjacency exception or the HERO shot's size. Log the exception explicitly against item 5 (cite the colliding item-4 exception by shot ID) rather than silently widening a shot that would blunt the storytelling beat. See §9.3's rubric-pass trace for a worked instance.

If all nine pass, advance to P3. If any fail, fix in place (this is a revision loop, not a restart) and re-run the rubric. An item-5 failure with a properly logged tiebreak exception (per the note above) counts as a pass, not a fail requiring a revision loop.

---

## 11. Fast checklist (appendix)

A condensed do/don't pass for a final skim before advancing — every line traces to a rule stated in full above. *(shot-grammar-directing.md §10)*

**Do:**
- Decide shot size by how internal the beat is, not by habit (§3.4, §3.5).
- Reserve the tightest shot in a scene for the storytelling shot; protect ECU/CU scarcity (§3.2, §10 rubric item 5).
- Keep OTS/single pairs matched in distance and eyeline (§3.6).
- Let blocking/actor movement do reframing work before adding a cut where it can (§3.4 "character introduction" row).
- State a one-sentence psychological reason before any unmotivated camera movement (§3.4, director cards).
- Chart a wide→tight arc across a scene's beats, not per-shot in isolation (§3.5).
- Default "character notices something" beats to the 3-shot POV/object/reaction unit (§3.7).
- Treat reaction shots as carrying equal or greater story weight than the action they react to (§3.6 point 3).
- Default to L-cuts on dialogue/reaction shots rather than cutting picture and audio together (§3.6 point 4, §5.2).
- Name one continuous sound bed per scene and reference it explicitly across every shot it carries (§5.4).

**Don't:**
- Don't cross the 180° axis without a deliberate, camera-visible crossing motion (§4.4, §5.1).
- Don't cut between same-subject shots with a size jump greater than one step, absent a stated Murch-priority exception (§4.4, §10 rubric item 4).
- Don't write 3+ interacting characters, high-speed/complex motion, or detailed hand macros into any shot (§4.1) — rewrite per §4.2 first, escalate REWRITE only as a last resort (§4.5).
- Don't push in on every emotional beat — overuse flattens the technique (§3.4, Fincher card).
- Don't default every scene to a soft transition — `transition_out` is `"hard"` unless a specific reason overrides it (§5.3).
- Don't leave an `audio` field generic or blank — name the actual sound (§5.4).
- Don't assume P4 will bundle adjacent shots into one generation — plan every shot's duration and adjacency as if it's its own generation (§8).
- Don't let continuity rules override emotion or story when the Rule of Six says they conflict (§3.8).
