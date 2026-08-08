# autopilot — the orchestrator (P0–P7)

## 0. Voice and authority

This skill runs the whole pipeline end to end. It is **plumbing, not craft**. It never picks a shot size, never writes a line of story, never judges whether an image "looks good" beyond the mechanical checklists in the grammars. Every creative decision was already made by `story-director/SKILL.md`, `shot-director/SKILL.md`, or one of the `production/*.md` grammars. Autopilot's job is: route to the right skill/grammar, enforce the budgets and gates `ARCHITECTURE.md` defines, call the generation tools, and log everything. If a step in this file ever looks like it's asking you to make a craft call, stop — that call belongs in one of the four documents above, not here.

No questions to the user, no confirmations, no pauses — except the one explicit `checkpoint_mode` stop point (§2.9) and the terminal report (P7). Everything else runs to completion or to a logged BLOCKED/compromise state.

Source contracts (read once, binding): `ARCHITECTURE.md` (state machine, film.json schema, gates, failure policy, backends), `story-director/SKILL.md`, `shot-director/SKILL.md`, `production/prompt-grammar.md`, `production/image-grammar.md`, `production/qc-protocol.md`, `scripts/*.ps1`.

---

## 1. Activation

### 1.1 Trigger phrases

Activate on any user message that combines **(a)** a story/scene/concept description with **(b)** a make-it intent. Examples of (b): "make me a film about...", "turn this into a movie/music video/episode...", "film this:", "shoot a spot for...", "create a short film where...". A bare story pitch with no production verb is not a trigger — wait for the make-it intent. A production verb with no content ("make me a film") is not enough either — there must be *something* to build from (even one line).

### 1.2 Resume-or-create check (run before anything else)

1. Derive a candidate slug from the prompt (§1.3).
2. Check `films/<slug>/film.json`. If it exists, this is a **resume**, not a new run — jump to §5 (Resumability), do not call `new-film.ps1`.
3. If it doesn't exist under the derived slug, also scan `films/*/film.json` for a `prompt` field that is a near-duplicate of the new prompt (same core nouns/premise). If found, treat as resume against that slug, not a fresh film — never spin up two workspaces for the same story idea.
4. Otherwise, this is new. Continue to §2.

### 1.3 Slug derivation

Extract the 3–6 most salient words from the prompt (drop articles/stopwords/verbs like "make," "a," "film," "about"), lowercase, hyphenate. Must match `^[a-z0-9][a-z0-9\-]*$` (new-film.ps1's validation). Example: "make me a film about a lighthouse keeper afraid of the dark" → `lighthouse-keeper-afraid-of-dark`. If the result collides with an existing unrelated slug, append `-2`, `-3`, etc.

### 1.4 Flag parsing

Scan the user's message for explicit overrides, applied in §2: runtime ("90 seconds," "make it 2 minutes"), format ("music video," "episode"), a music file path, a budget cap, backend ("mock"/"dress rehearsal"/"live"/"real"), checkpoint mode ("show me the story first," "check in before generating," "let me review the plan"). Anything not stated is computed by the rules below — never asked.

---

## 2. P0 — INTAKE

Runs once per new film. Produces the seeded `film.json` that P1 reads.

### 2.1 Scaffold the workspace

Call `scripts\new-film.ps1 -Slug <slug> -Prompt "<verbatim prompt>" -Format <best guess or default> -Backend <mock|live, from §1.4 or default mock>`. This creates the directory tree and a placeholder `film.json` at `state: P0_INTAKE`. Everything from §2.2 onward **overwrites** the placeholder fields the script seeded conservatively (`format`, `runtime_target_s` if needed, and always `scope`, `budget`) — per the script's own header note, its scope caps are a deterministic placeholder and real computation is this skill's job.

### 2.2 Classify format

Decision order (first match wins; never ask):

| Priority | Cue in the prompt | Format |
|---|---|---|
| 1 | Song lyrics quoted/pasted, or explicit artist/song framing ("a music video for my song," "lyrics:") | `music-video` |
| 2 | "episode," "pilot," serialized cues ("season," "next time on," a named recurring show) | `episode` |
| 3 | "trailer for," "teaser," framed as a preview of a larger (possibly nonexistent) work | `trailer` |
| 4 | Product/brand framing — names a product, a company, a CTA, an ad-style pitch ("a 30-second spot for...") | `spot` |
| 5 | Everything else — a story, scene, character, or premise with no format cue above | `short-film` |

`series` is not classified here — it is out of v1 scope per `ARCHITECTURE.md`; if the user explicitly says "series" or "season," classify as `episode` and let story-director log the series-bible gap per its own table row.

### 2.3 Set runtime

If the user stated a runtime (§1.4), use it verbatim (seconds). Otherwise use the format default (matches `new-film.ps1` and `ARCHITECTURE.md` P0):

| Format | Default runtime |
|---|---|
| `spot` | 30s |
| `trailer` | 45s |
| `music-video` | song length if a music file/lyrics with timing were supplied, else 75s |
| `short-film` | 120s |
| `episode` | 180s |

### 2.4 Compute scope caps — MICE length formula, translated to screen time

Source: `research/short-story-craft-mice.md` §"The length formula" — `story length ≈ (characters + locations) × 750 words × MICE_threads ÷ 1.5`, used there as a **diagnostic**, not a precision instrument. Translate to screen time in two independent steps (element budget and thread budget are separate knobs, not solved simultaneously — solving them jointly double-penalizes thread count, which produces caps tighter than the research's own worked anchor).

**Step A — word budget from runtime.**
```
word_budget = runtime_target_s × 50
```
The 50 words/screen-second constant is derived, not invented: plug the research file's own anchor ("a 30s spot supports ~2 characters, 1 location, ~1 thread") into the formula: `(2+1) × 750 × 1 ÷ 1.5 = 1500 words` for a 30s spot → `1500 ÷ 30 = 50 words/s`.

**Step B — element cap (characters + locations) from the word budget, at baseline 1 thread.**
```
max_total_elements_raw = floor(word_budget ÷ 500)      [500 = 750 ÷ 1.5, the formula's
                                                          per-element word cost at 1 thread]
max_total_elements = clamp(max_total_elements_raw, 2, format_ceiling)
```
`format_ceiling` (a hard sanity bound — ARCHITECTURE.md's "budget is a first-class constraint" principle; without it, long runtimes imply implausibly large casts):

| Format bracket | format_ceiling |
|---|---|
| `short-film`, `spot`, `trailer` | 4 |
| `music-video`, `episode` | 5 |
| Any format with `runtime_target_s` > 900s (feature-equivalent) | 8 |

Split the total, characters weighted higher (stories need more characters than locations more often than the reverse):
```
max_characters = ceil(max_total_elements × 0.6), minimum 1
max_locations  = max_total_elements − max_characters, minimum 1
```

**Step C — mice_threads cap**, from the same runtime brackets `story-director/SKILL.md` §3b already uses for structure choice (single source of truth — P0 and P1 must never disagree about which bracket a runtime falls in):

| `runtime_target_s` | mice_threads cap |
|---|---|
| ≤ 90s | 2 |
| 91–300s | 2 |
| 301–900s | 3 |
| > 900s | 4 |

**Self-check this computation against the anchor before trusting it:** at 30s, word_budget=1500, max_total_elements_raw = floor(1500÷500) = 3, clamp(3,2,4)=3, characters=ceil(1.8)=2, locations=1, threads cap=2 → `{2, 1, 2}` — matches the research anchor exactly. If a future edit to the constants breaks this check, the constants are wrong, not the anchor.

These are **maximums**, not targets. story-director's own §4 compression logic and §a "invention fills gaps, never pads" rule govern actual usage — a thin one-line prompt should use far less than the cap.

### 2.5 Compute budget block

```
est_clips        = ceil(runtime_target_s ÷ 6)                    [6s = EDL default duration]
regen_multiplier = 1.5                                            [default; shot-director/qc-protocol
                                                                     may report ≥30% action shots after
                                                                     P2, which raises this to 2.0 — see §3.2]
generations_used  = 0
est_cost_usd      = round(est_clips × regen_multiplier × 0.40, 2)  [$0.40/clip video-gen anchor,
                                                                     research/case-studies-ai-constraints.md
                                                                     §C6: $12 / 30 six-second clips = $0.40/clip.
                                                                     Reference-image cost (~$0.08/image, same
                                                                     §C6 anchor) is folded in as noise at this
                                                                     stage — P3 logs its own actual spend.]
```
`est_cost_usd` is this skill's own addition to the manifest (not in the base schema in `ARCHITECTURE.md`) — same pattern `prompt-grammar.md` uses for `production.locked_prefix`. It exists purely for the credit-safety check in §4.4 and the P7 report; on `backend: mock` it is tracked identically but never a real dollar.

If the user stated a budget cap (§1.4) below `est_cost_usd`, do not silently exceed it — log a note in `film.json.log` and proceed (story-director has no lever to shrink dollar cost directly; the lever is scope caps, so a stated budget cap that's tighter than the computed estimate should tighten `format_ceiling` in §2.4 before scope is finalized, not be discovered after P1 has already written a package).

### 2.6 Write film.json

Overwrite `format`, `runtime_target_s` (if a flag changed it from the scaffold default), `scope`, and `budget` in `film.json` with the values from §2.2–2.5. Set `checkpoint_mode` per §1.4 (default `false`). Append a log entry: `{"phase":"P0","event":"intake classified: format=<f>, runtime=<r>s, scope={...}, est_clips=<n>, est_cost_usd=<c>"}`. Set `state: "P1_STORY"`.

### 2.7 P0 gate

Caps are non-degenerate (`max_characters ≥ 1`, `max_locations ≥ 1`, `mice_threads ≥ 1`) — always true by construction (§2.4's `minimum 1` / `clamp(...,2,...)` floors). This gate cannot fail; the real scope-vs-prompt reconciliation is `story-director`'s job (its own self-check rubric item 6, run at the end of P1). Autopilot does not pre-judge whether the prompt "fits" — it hands over caps and lets story-director compress per its §4.

### 2.8 Advance

Proceed directly into the phase execution loop (§3) at P1, unless §2.9 applies.

### 2.9 Checkpoint mode

If `checkpoint_mode` is `true`: run P1 only, then **stop**. Present to the user: the story package summary (logline, structure choice, characters, scene count), the computed scope/budget, and ask for a go-ahead to continue into P2–P7. Do not run P2 onward until the user responds. If `checkpoint_mode` is `false` (default): run P1 through P7 continuously, no pauses, per §3.

### 2.10 Worked example — P0 end to end

Prompt: *"make me a film about a lighthouse keeper who's afraid of the dark"*

1. §1.1 trigger: story description + "make me a film about" → activate.
2. §1.2: no `films/lighthouse-keeper-afraid-of-dark/film.json` exists, no near-duplicate prompt in `films/*` → new film.
3. §1.3 slug: `lighthouse-keeper-afraid-of-dark`.
4. §1.4 flags: none stated → all defaults.
5. §2.1: `new-film.ps1 -Slug lighthouse-keeper-afraid-of-dark -Prompt "make me a film about a lighthouse keeper who's afraid of the dark" -Format short-film -Backend mock`.
6. §2.2 format: no music/episode/trailer/product cue → default `short-film`.
7. §2.3 runtime: no stated runtime → format default `120s`... but this specific prompt is the one used as `story-director`'s own §7 mini-example at `runtime_target_s: 60`, which means in that worked case the user (or a prior flag) set 60s explicitly; absent any stated runtime here, autopilot uses the true default of 120s — the two documents' examples are independent illustrations, not a shared fixture, and this skill must not silently borrow a runtime from another skill's example.
8. §2.4 scope at 120s: `word_budget = 120 × 50 = 6000`. `max_total_elements_raw = floor(6000 ÷ 500) = 12`, clamped to `format_ceiling = 4` (short-film) → `4`. `max_characters = ceil(4 × 0.6) = 3`, `max_locations = 1`. `mice_threads` cap: 120s falls in 91–300s → `2`. Scope written: `{max_characters: 3, max_locations: 1, mice_threads: 2}`.
9. §2.5 budget: `est_clips = ceil(120 ÷ 6) = 20`. `regen_multiplier = 1.5`. `est_cost_usd = round(20 × 1.5 × 0.40, 2) = 12.00`.
10. §2.6: film.json overwritten with the above, `state: "P1_STORY"`, log entry written.
11. §2.9: `checkpoint_mode` false (default) → proceed straight into §3 at P1. story-director will use at most 3 characters/1 location/2 threads but, per its own §a invention rule, will likely use far fewer for a one-line prompt like this (its own worked example uses 1 character, 1 location, 2 threads) — the caps are headroom, not a quota to fill.

---

## 3. Phase execution loop (P1–P7)

For every phase: read the stated inputs, apply the stated skill/grammar, write the stated outputs, run the stated gate, then update `film.json.state` and append a log entry before moving on. Never skip the gate. Never advance state past a failed gate without exhausting the phase's own revision/retry allowance first (§7).

### 3.1 P1 — STORY

- **Read:** `film.json` intake block (`prompt`, `format`, `runtime_target_s`, `scope`).
- **Apply:** `story-director/SKILL.md` in full — autopilot *becomes* story-director for this phase, running its procedure (a)→(j) exactly as written, including its self-check rubric (§5 of that skill) and its own revision-loop cap (2). This is the same one-agent model the sibling `ai-film-pipeline` repo uses for its directors — the skill is operating instructions the current agent adopts, not a separate process to shell out to.
- **Write:** `story/story-package.md`, `story/characters/<name>.md` (one per character), `story/world.md`. Also seed `film.json.characters[]` from the story package's character list — one entry per character: `name` (from `story/characters/<name>.md`), `refs` (the planned reference-image paths P3 will generate into, `references/characters/<slug>/{face,front,rear}.png` — paths only, the files don't exist yet), `higgsfield_id: null`. This is the array P3 later populates in place with the real `higgsfield_id` per character (§3.3) — P1 is what creates the entries, P3 only fills the one field it owns.
- **Gate:** story-director's own §5 rubric passes (or ships with a logged compromise after 2 loops, per that skill's own rule).
- **film.json update:** `state: "P2_SHOTS"`. Log: `{"phase":"P1","event":"story package written: <N> scenes, <N> characters, <N> locations, structure=<chosen framework>"}`. If compression (story-director §4) was applied, log a second entry naming what was merged/implied.

### 3.2 P2 — SHOTS

- **Read:** `story/story-package.md` (scene list, characters, world, music intent).
- **Apply:** `shot-director/SKILL.md` in full — same one-agent adoption model as P1. Run its procedure §3 per scene, the reliability filter §4, cut logic §5, MV mode §6 if active, and its self-check rubric §10 (2-loop cap).
- **Write:** `shots/shot-plan.md`, `shots/edl.json`.
- **Gate:** shot-director's §10 rubric passes.
- **film.json update:** `state: "P3_ASSETS"`. Log: `{"phase":"P2","event":"EDL written: <N> shots, runtime delta <±%>"}`. Recompute `budget.regen_multiplier`: if ≥30% of EDL shots have `beat_type: "action"` (the controlled field shot-director's `edl.json` now carries per `shot-director/SKILL.md` §9.2 — this replaces the earlier, looser "action-fragment/multi-character beats" wording with the concrete field), set `regen_multiplier = 2.0` and re-log `est_cost_usd` (§2.5's formula, same constants). Also, at this same exit point: reset `budget.est_clips` to the actual EDL shot count (`count(edl.shots)`, replacing P0's `ceil(runtime_target_s ÷ 6)` estimate now that the real shot list exists) and recompute the film-wide regen pool as `est_clips × regen_multiplier` (the pool `qc-protocol.md` §7 draws from at P5). Log both — the recomputed `est_clips` and the recomputed regen pool — in the same or an adjacent log entry. This is the one place P2's output feeds back into P0's budget numbers — not a re-litigation of scope, just the cost model catching up to the real shot mix.

### 3.3 P3 — ASSETS

- **Read:** `story/characters/<name>.md`, `story/world.md`, `shots/edl.json` (which `@tag` references each shot needs).
- **Apply:** `production/image-grammar.md` mechanically, per character (face → `create_character` → front/rear, §1 of that grammar) and per location (wide + detail plate, §5). Run the grammar's own pre-generation assertion checklist (§7) before every call — a failed assertion is a composition bug, re-compose, don't burn a QC attempt on it.
- **Backend call** (§4.1 below decides live vs mock):
  - `create_character` → returns `higgsfield_id`, written to `film.json.characters[].higgsfield_id`.
  - `generate_image` → per reference file.
- **QC:** every image through `qc-protocol.md` §9 (Image QC) immediately after generation — up to 3 attempts per file before BLOCKED (that section's own budget).
- **Write:** `references/characters/<slug>/{face,front,rear}.png`, `references/environments/<loc-slug>/{wide,detail}.png`. Write `film.json.production.locked_prefix` (world_lock + per-character identity lines, per `prompt-grammar.md` §5) at this phase — it is derived from the same visual-identity paragraphs P3 just used, condensed to the identity-essentials sentence.
- **Gate:** every reference the EDL's `references` arrays need exists and is `KEEP` (or the character/location is flagged `BLOCKED` and surfaced — `qc-protocol.md` §9's 3-attempt image budget, same handling as §7.1's tool-failure BLOCKED path).
- **film.json update:** `state: "P4_GENERATION"`. Log one entry per asset set completed, one summary entry: `{"phase":"P3","event":"assets complete: <N> characters, <N> locations, <N> BLOCKED"}`.

### 3.4 P4 — GENERATION

- **Read:** `shots/edl.json`, `story/characters/*.md`, `film.json.production.locked_prefix`, `references/`.
- **Credit safety check (run once, before the first `generate_video` call of this phase):** compute `planned_generations = count(edl.shots) × budget.regen_multiplier` and `planned_cost = planned_generations × 0.40`. Log: `{"phase":"P4","event":"generation plan: <N> shots, est <planned_generations> generations, est $<planned_cost>"}`. This is the number §4.4's mid-run halt check compares against.
- **Compose:** for every EDL entry, apply `production/prompt-grammar.md` mechanically (§1–§9 of that grammar: ten blocks, FOV ladder, locked prefix, mode selection, duration/cuts, adjacency). Run its own pre-generation assertion gate (§10) before the call fires — a failure sends the prompt back through composition, not through QC, and does not consume regen budget.
- **Backend call** (§4.1): `generate_video`, poll `get_generation_status` (§4.2 for polling mechanics), download/copy the completed asset to `clips/shot_NN_v01.mp4`.
- **Write:** one clip per EDL entry (first attempt `_v01`; regenerations from P5 increment the version). Update `film.json.shots[]` entries (`id`, `status`, `clip`, `generations`) and `film.json.budget.generations_used` after every call. `status` lifecycle: set to `"PENDING_QC"` the moment a clip lands on disk for that shot (this is the interim value between generation and QC — never leave a landed clip's `status` at whatever pre-generation placeholder it held); P5 is what advances it out of `"PENDING_QC"` to `"KEEP"` or triggers a REGEN (new clip, `status` returns to `"PENDING_QC"` for the new version) per qc-protocol's verdict tree.
- **Gate:** every EDL entry has at least one completed clip on disk.
- **film.json update:** `state: "P5_QC"`. Log: `{"phase":"P4","event":"generation complete: <N> clips, <N> generations used, $<actual> vs $<planned_cost> estimate"}`.

### 3.5 P5 — QC

- **Read:** every clip in `clips/`, `references/`, `shots/edl.json`, `film.json`'s generation log (for the §2f prompt-conformance text check).
- **Apply:** `scripts\extract-frames.ps1 -Clip <path>` at 1fps for every clip, then `production/qc-protocol.md`'s verdict tree (§5 of that file) per clip: §2f prompt-conformance first (cheap, doesn't touch regen budget), then §2a–2e/2g/2h, then the adjacent-pair pass §4 once every clip in a scene individually passes. Every REGEN carries the specific fix instruction from qc-protocol §6, fed back into a re-composed `prompt-grammar.md` prompt (not a bare retry) before the next `generate_video` call.
- **Regen budget accounting:** enforced exactly as `qc-protocol.md` §7 specifies — 2 regens per shot hard cap (3 attempts total), film-wide pool `est_clips × regen_multiplier`, storytelling (`HERO:`) shots draw from the pool first near exhaustion. Same-category-FAIL-twice-in-a-row → REWRITE flag (§4.3 below), not a third blind regen.
- **Write:** `clips/qc/<shot>_<version>/frame_NNN.png` (extraction), `clips/qc/report.md` (verdicts), `film.json.shots[].status` (`KEEP` / `best-take-wins` / `BLOCKED`), best-take-wins/`EDL_DEFECT` log entries per qc-protocol §8.
- **Gate:** every EDL slot has a `KEEP` clip or a logged best-take-wins entry (qc-protocol §10).
- **film.json update:** `state: "P6_ASSEMBLY"`. Log: `{"phase":"P5","event":"QC complete: <N> KEEP, <N> best-take-wins, <N> REWRITE escalations"}`.

### 3.6 P6 — ASSEMBLY

- **Read:** `film.json.shots[]` (KEEP clips), `shots/edl.json`.
- **Apply:** `scripts\assemble.ps1 -Film <slug>`. No craft decision here — the script owns normalization, hard-cut concat (v1 scope: hard cuts only, no crossfade/dissolve — non-hard `transition_out` values are logged and downgraded, per the script's own header note), audio fade/duck if `audio/music.mp3` exists, title/tail cards. If `format = music-video`, no vertical cutdown is produced in v1 — log this explicitly as a v1 scope note (the script does not implement it; do not attempt a manual cutdown outside the script).
- **Write:** `output/<slug>-master.mp4`.
- **Gate:** master file exists, duration within tolerance of `runtime_target_s` (the script's own concat arithmetic — no separate check needed beyond confirming the file and its ffprobe duration), audio track present.
- **film.json update:** `state: "P7_DELIVERY"`. Log: `{"phase":"P6","event":"assembled <output path>, duration <Ns>, <N> non-hard transitions downgraded"}`.

### 3.7 P7 — DELIVERY

- **Write:** `output/production-report.md`. Template:

```markdown
# Production Report — <slug>

## What was made
<format, runtime, one-paragraph synopsis, output file path>

## Craft decisions and why
- Structure: <chosen framework> — <story-director's cited rule>
- MICE threads: <threads used> — <why, cited>
- Characters/arcs: <one line per character, arc type + why>
- Shot approach: <notable coverage/reliability-rewrite decisions from shot-plan.md's Reliability notes>
(cite the specific research file + section for each, pulled from story-package.md §2/§3 and shot-plan.md's per-scene notes — do not restate the whole package, summarize the decisions with their citations)

## Budget: actual vs estimate
| | Estimated (P0) | Actual |
|---|---|---|
| Clips | <est_clips> | <count> |
| Generations | <est_clips × regen_multiplier> | <budget.generations_used> |
| Cost | $<est_cost_usd> | $<actual, generations_used × 0.40> |

## Compromises
<every best-take-wins entry from film.json.log, every BLOCKED asset, every REWRITE escalation, every EDL_DEFECT flag, every credit-safety halt (§4.4) — one bullet each, with the shot/asset ID and what's imperfect about it>

## How to iterate
This film is resumable and steerable. Examples:
- "redo shot 7 darker" → targeted P4 rerun of shot_07 with an adjusted prompt (see §6 of autopilot/SKILL.md)
- "change the ending" → targeted P1 rerun for the affected scene(s), cascading only what changed
Say what you want changed; nothing else in the film is touched.
```

- **Gate:** none — this is the terminal phase.
- **film.json update:** `state: "P7_COMPLETE"`. Log: `{"phase":"P7","event":"delivered: <output path>, report: <report path>"}`.

---

## 4. Mechanics that apply across phases

### 4.1 Backend switch

`film.json.backend` is `"mock"` or `"live"`, set once at P0 (§2.1) and never changed mid-run without an explicit user request. Every P3/P4 tool call branches on it:

| Operation | `backend: live` | `backend: mock` |
|---|---|---|
| `create_character` | Higgsfield MCP tool `create_character` (load via `ToolSearch` if deferred) | `scripts\mock-higgsfield.ps1 -Op create_character -Name <slug> -Film <film-slug>` |
| `generate_image` | MCP `generate_image` | `mock-higgsfield.ps1 -Op generate_image -PromptFile <path> -OutFile <path> -Film <slug>` |
| `generate_video` | MCP `generate_video` | `mock-higgsfield.ps1 -Op generate_video -PromptFile <path> -OutFile <path> -DurationS <n> -Film <slug>` |
| `get_generation_status` | MCP `get_generation_status` | `mock-higgsfield.ps1 -Op get_generation_status -JobId <id> -Film <slug>` |

Every downstream seam — composition, polling, download paths, QC frame extraction, assembly — runs identically regardless of backend (`ARCHITECTURE.md`'s design principle). The mock script writes real prompt text to `shots/prompts/shot_NN.md` first (same as the live path would), then passes `-PromptFile` to that file — never inline the prompt as a parameter for either backend, always write it to disk first so `film.json`'s generation log (read by qc-protocol §2f) can cite the exact file.

### 4.2 Polling mechanics (P3/P4)

After every `generate_image`/`generate_video` call: poll `get_generation_status` starting at a 3s interval, doubling up to a 30s ceiling (3s, 6s, 12s, 24s, 30s, 30s...), until `status: "completed"` or a hard timeout (10 minutes live, 60 seconds mock — the mock backend's own documented behavior flips to `"completed"` only on the **second** poll, by design, specifically to exercise this loop; never special-case mock to skip polling). On `status: "failed"` or timeout, apply the tool-failure retry policy (§5.1).

### 4.3 REWRITE routing (P2 ↔ P1, P5 ↔ P2)

Two distinct REWRITE paths exist — do not conflate them:
- **Shot-level, at P2:** shot-director's own reliability filter (its §4.2) re-expresses an unrenderable beat internally; this never leaves P2 and autopilot does nothing but let the phase run.
- **Scene-level escalation, P2 → P1:** shot-director flags a scene `REWRITE` when no renderable re-expression exists (its §4.5). Autopilot re-invokes `story-director/SKILL.md` for **that scene only** — re-run steps (f)/(g) of story-director's procedure for the affected scene, leaving every other scene's package untouched, then re-run shot-director on just that scene's shots. Cap: 2 rounds per scene (shared cap between story-director's own escalation counter and this one — they are the same counter, not two separate caps). On the 3rd failure, fall back to the scene's designated storytelling shot alone (shot-director §4.5's own fallback) — do not attempt a 3rd story rewrite.
- **Clip-level escalation, P5 → P2:** qc-protocol's verdict tree (§5) flags REWRITE when the same QC category fails twice consecutively on one shot. This routes to shot-director for that shot's beat only (not the whole scene) — re-run shot-director's §3.4/§4.2 for that one beat, producing a revised EDL entry, then re-enter P4 for that shot alone. Same 2-round cap, same fallback.

### 4.4 Live-backend credit safety (P4)

Before P4's first generation call, §3.4 already logged `planned_generations` and `planned_cost`. During the phase, before every subsequent `generate_video` call, check:
```
if budget.generations_used > (planned_generations × 2):
    halt P4 immediately (no further generate_video calls this run)
    set state to "P4_GENERATION_HALTED"
    log: {"phase":"P4","event":"credit safety halt: generations_used=<n> exceeds 2x plan (<planned_generations>)",
          "shots_remaining": [...]}
    surface this prominently in production-report.md's Compromises section, do not proceed
    silently to P5 with partial clips — this is a stop, not a downgrade.
```
This check runs identically on `backend: mock` (no real money at risk, but runaway-loop protection matters there too) — the halt behavior is the same, only the dollar figures in the log are fake.

---

## 5. Resumability

On activation against an existing `films/<slug>/film.json` (§1.2 already routed here):

1. Read `film.json.state`. Log a resume entry: `{"phase":"<current phase>","event":"resumed run"}`.
2. **Never regenerate an artifact already marked `KEEP`** — this applies to reference images (P3), clips (P4/P5), and the assembled master (P6). Re-entering a phase means finishing what's incomplete in it, not restarting it.
3. Jump straight to the phase named in `state` and continue the phase execution loop (§3) from there, applying that phase's own inputs/outputs/gate as normal.
4. If `state` is a `_HALTED` variant (§4.4) or a scene/shot is `BLOCKED`, resuming does not auto-retry it — report the blocked item and wait for either a targeted-iteration instruction (§6) or an explicit "continue anyway" from the user before spending more generations on it.
5. If `film.json` exists but has no `log` entries past `P0`, the run never got past intake — just continue the loop from `state` normally, no special handling needed.

---

## 6. Targeted iteration mode

Triggered by a user instruction referencing an existing film by name/slug plus a specific change ("redo shot 7 darker," "change the ending," "make the lighthouse keeper younger-looking" [describe by wear, not age — relay this framing back to story-director if it re-touches the visual-identity paragraph]). Decision rule for which phase to re-enter:

| User asks for... | Re-enter at | Scope of the rerun |
|---|---|---|
| A single shot's look/framing/motion ("darker," "wider," "slower") | **P4** for that shot only | Adjust the composed prompt (`prompt-grammar.md` fields implicated by the request — e.g. "darker" touches Capture Realism/World Plate lighting language), regenerate `shot_NN_v(next)`, re-run P5's QC on just that clip, re-run P6 if the master needs re-assembly. Nothing else in the EDL or story is touched. |
| A shot's camera choice implies a different beat entirely (not just a render tweak — "make this a close-up instead," "cut this shot") | **P2** for that scene | Re-run shot-director's §3 for the affected scene, producing a revised `edl.json` slice; cascade to P3 only if a new reference is needed, then P4 for the new/changed shots, P5, P6. |
| A story/plot/character change ("change the ending," "she should refuse instead") | **P1** for the affected scene(s) only | Re-run story-director's procedure for just those scenes (steps f/g at minimum; step d if a character's want/need is implicated), then cascade: shot-director re-plans only the changed scenes (P2), P3 only for any new/changed reference, P4 only for the changed shots, P5 on those, P6 full re-assembly (assembly always re-runs in full — it's cheap and there's no partial-master concept). |
| A global change (music, title, overall grade note) | **P6** only | No upstream rerun — `assemble.ps1` handles title/audio; a "grade" request has no lever in v1 scope (no post color pass) — log it as an unsupported request in the response, do not fake it by re-touching Capture Realism prompts film-wide (that would silently multiply cost against no user-approved budget). |

In every row: **preserve everything not named**. Do not re-touch other scenes' story, other shots' EDL entries, or already-KEEP clips outside the named scope. Log the targeted rerun the same as any phase entry (`{"phase":"<P#>","event":"targeted iteration: <what changed>, scope: <shot/scene IDs>"}`), and re-run assembly (P6) at the end so the master reflects the change — P6 is the one phase a targeted iteration always touches, since the delivered file must be current.

---

## 7. Failure policy (ARCHITECTURE.md, operationalized)

### 7.1 Tool-call failure (any `generate_*`/`create_character`/`get_generation_status` call)
Retry ×2 with backoff (same 3s→30s doubling as §4.2). On the 3rd failure: log it, mark the shot/asset `BLOCKED`, continue the queue with everything else — one blocked shot never stalls the whole phase. Surface every `BLOCKED` item in the P7 report's Compromises section.

### 7.2 QC REGEN caps
Exactly `qc-protocol.md` §7: 2 regens/shot (3 attempts), film-wide pool `est_clips × regen_multiplier`. On exhaustion: best-take-wins, logged (qc-protocol §8) — never stall the pipeline waiting for a perfect clip.

### 7.3 REWRITE loop cap
2 rounds per scene, shared between the P2↔P1 and P5↔P2 paths for that scene (§4.3). On the 3rd failure: fall back to the scene's single storytelling shot carrying the whole scene (shot-director §4.5's fallback) — never a 3rd rewrite attempt.

### 7.4 Budget exhaustion
Best-take-wins + logged compromise (§7.2) is the per-shot mechanism. The film-wide credit-safety halt (§4.4) is the run-wide mechanism — they are not the same thing: a single shot can exhaust its own regen budget without the film-wide 2× threshold being hit, and vice versa (many shots each using a small overage can add up to the 2× threshold before any single shot exhausts its own cap). Check both, independently, everywhere §7.2 or §4.4 apply.

### 7.5 Any phase resumes from film.json
Idempotent — §5 (Resumability) governs this uniformly; no phase has a special-case resume rule beyond "don't regenerate KEEP artifacts."

---

## 8. Closing note

Every table, threshold, and formula in this file exists to keep the pipeline moving without a human in the loop — none of it is a creative opinion. If a future edit to this skill starts encoding a preference about story, shots, prompts, or image composition, that edit belongs in `story-director/SKILL.md`, `shot-director/SKILL.md`, or the relevant `production/*.md` grammar instead. Autopilot routes, budgets, gates, calls, and logs — nothing else.
