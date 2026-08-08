# Pipeline walkthrough — one prompt, start to finish

This walks the pipeline's own canonical example — "**a lighthouse keeper who's afraid of the dark**" —
through every phase, quoting the actual worked examples in the skill files rather than inventing new ones.
`story-director/SKILL.md` §7 works this premise as a single-character piece (Mara); `shot-director/SKILL.md`
§9.3 works its own shot-planning illustration of the same premise as a two-character variant (the keeper +
a rescued stranger), built specifically to exercise conversation coverage and the multi-character
reliability filter. This walkthrough follows P0–P1 through Mara's package, then P2 onward through
shot-director's own worked shots — two skill files, same premise, each choosing the cast size that best
demonstrates its own rules. Worth flagging explicitly: the two worked examples imply different scope caps
(1 character vs. 2) — a single real run through this pipeline would have P0 compute caps for 2 characters
(the max the prompt's premise ever needs) before P2 could plan the shot list this walkthrough quotes below,
so treat the P1→P2 handoff here as illustrative of each skill's own rules, not a literal single run's
trace.

## P0 — INTAKE

Input: `"a lighthouse keeper who's afraid of the dark"`, no flags.

P0 classifies this as `format: short-film` (no music/episode/spot signal), and — per
`story-director/SKILL.md`'s worked example — sets:

```
runtime_target_s: 60
scope: { max_characters: 1, max_locations: 1, mice_threads: 2 }
```

The scope numbers aren't arbitrary: they come from the MICE length formula
(`research/short-story-craft-mice.md` §"The length formula") applied to a 60-second runtime — one
character, one location, two threads is what a single clean emotional punch can afford at this length.
Budget: `est_clips ≈ runtime_target_s ÷ 6s`, so roughly 10 clips, with a 1.5× regen multiplier baked in
from the start (`ARCHITECTURE.md` §P0). This is the gate check: if the prompt had demanded an ensemble
cast at this runtime, P0 would force `story-director` to compress rather than silently widening the scope.

## P1 — STORY (story-director)

`story-director/SKILL.md` runs its full (a)→(j) procedure and produces `story/story-package.md`. The
skill's own worked example (§7) for this exact prompt:

- **Structure:** kishōtenketsu (Ki/Shō/Ten/Ketsu), chosen because the prompt is a character vignette with
  no natural antagonist — the tone-override rule (§3b rule 3), not the default runtime≤90s single-reversal
  table pick.
- **MICE threads:** Character (her fear of the dark) nested inside Event (the lamp mechanism fails) —
  Character opens first and closes last, per the box rule.
- **Character (Mara)** — want: *keep the lamp lit without ever setting foot in the dark stairwell alone at
  night.* Need/lie: *accept that the dark is survivable* / *"if I ever stop watching the dark, it will
  take someone I love, the way it took my father."* Want ≠ need, checked by the self-check rubric.
- **Beat sheet:** Ki (0–20%, the obsessive ritual) → Shō (20–45%, the workaround fails) → Ten (45–75%,
  forced descent, loses her light) → Ketsu (75–100%, fixes it by touch, lingers in the dark a beat longer
  than needed).
- **World:** the lighthouse's lamp room and stairwell, sensory-anchored to "the low mechanical hum of the
  gearbox vibrating up through the iron stair treads," genre-locked by "a brass, hand-wound gearwork lamp
  mechanism."
- **Music intent:** diegetic-only — no explicit music request in the prompt, so the default rule applies.

The package's own self-check (`story-director/SKILL.md` §5, run inline in the worked example) passes on
loop 0: threads nest correctly, all four beats land within 5% of the kishōtenketsu targets, every scene
turns a value, the opening establishes who/where/genre in one glance, and the climax — reseating the gear
by touch — dramatizes the controlling idea instead of stating it. No revision needed.

## P2 — SHOTS (shot-director)

From here the walkthrough follows `shot-director/SKILL.md`'s own worked mini-example (§9.3), which plans
the same premise as a wordless three-scene, 60-second piece with a second character (a rescued stranger)
introduced specifically to exercise the conversation-coverage and reliability-filter rules P1's solo
package wouldn't touch. `shot-director` never rewrites what P1 decided — it only decides how the camera
shows it — so treat this as the shot-planning layer doing its job on the same kind of input, not a
contradiction of Mara's package.

Every scene gets a **storytelling shot** first (§3.2, marked `HERO:` in the EDL) before any other shot in
the scene is planned, and every beat is sized off the beat-type decision table (§3.4) rather than habit.
Three shots from the actual `shots/edl.json` (`shot-director/SKILL.md` §9.3):

```json
{ "id": "shot_04", "scene": 1, "beat": "reaction — she looks away", "beat_type": "suspense",
  "duration_s": 4, "size": "ECU", "angle": "eye", "movement": "slow push-in",
  "subject": "the keeper's face", "story_job": "HERO: proves the paralysis is a choice, not ignorance",
  "audio": "storm bed continues, no score", "references": ["@keeper_ref"],
  "adjacency": { "cut_from": "shot_03", "screen_direction": "static", "size_step": "+1" } }
```

That's the scene's hero shot — the tightest frame, reserved for the moment the value shift actually lands,
per the ECU/CU-scarcity rule (§10 rubric item 5: tight sizes only at storytelling shots, or the punch reads
as wallpaper).

```json
{ "id": "shot_09", "scene": 2, "beat": "she registers the cold, decides", "beat_type": "reaction",
  "duration_s": 4, "size": "MCU", "angle": "eye", "movement": "slow push-in",
  "subject": "the keeper's face; stranger's hand near-frame, soft focus",
  "story_job": "HERO: value shift lands here, on her face, not on a hand macro — reliability rewrite (§4.2)",
  "audio": "storm bed continues, quieter (interior)", "references": ["@keeper_ref", "@stranger_ref"],
  "adjacency": { "cut_from": "shot_08", "screen_direction": "static", "size_step": "+1" } }
```

This one shows the **reliability filter** at work: the story beat as originally written was "her hand
grips his frozen hand" — a detailed-hand-macro avoid-list violation (§4.1). Shot-director didn't cut the
beat; it re-expressed the same story value (*he's freezing, she's decided to help*) onto her face instead,
with the cold proven by a separate insert shot (`shot_10`, water dripping from his sleeve) rather than a
hand in macro focus. Same story information, delivered through shots the generation model can actually
render.

The ending mirrors the opening deliberately: scene 3's hero shot (`shot_14`, ECU, "her face as the lamp
catches") is composed to match `shot_04`'s size and eyeline exactly — `story_job: "HERO: answers shot_04
exactly — same size, same eyeline, opposite choice"` — so the answer to the film's central question reads
as an answer, not just a new shot. Runtime check for the full 16-shot EDL: 63s planned vs. 60s target,
+5%, inside the ±10% gate.

`shots/shot-plan.md` carries the human-readable rationale for every row in the table above — the *why*
behind each size/angle/movement choice, tied back to the scene's one-thing, so a person reviewing the plan
doesn't have to reverse-engineer it from the JSON.

## How a prompt gets composed (P4 prep)

`production/prompt-grammar.md` §11 works a full example of turning one EDL entry into a finished Seedance
prompt. Input (a different shot, `shot_03`, "the keeper climbing the spiral stairs toward the lamp room"):

```json
{ "id": "shot_03", "scene": 1, "beat": "opening image", "beat_type": "establish",
  "duration_s": 6, "size": "EWS", "angle": "eye", "movement": "static",
  "subject": "the keeper climbing the spiral stairs toward the lamp room",
  "references": ["@keeper_ref", "@lighthouse_plate"],
  "audio": "footsteps ringing on iron stairs, distant foghorn, wind pressing against the glass — no music" }
```

becomes a ten-block prompt — Scene & Mood, Frame Map, Subject Lock, Movement, Last Frame, World Plate,
Sound Bed, Capture Realism, Camera Capture — with the character's locked visual-identity paragraph pulled
in verbatim at the Subject Lock block, the shot's `size` (`EWS`) mapped to its FOV-degree ladder entry
(107°/15mm), and the `audio` field copied through to Sound Bed unedited: *"Diegetic only — footsteps
ringing on iron stairs, distant foghorn, wind pressing against the glass, no music, no dialogue except
what is physically spoken in frame."* No name, no brand, no age number appears anywhere in the composed
prompt — see the full text in `production/prompt-grammar.md` §11.

## P4 — GENERATION, per backend

For every EDL entry, P4 calls `generate_video` with the composed prompt, the shot's duration, and the
resolved reference IDs, then polls `get_generation_status` until it completes, then downloads to
`clips/shot_NN_v01.mp4`.

- **`backend: "mock"`:** the same call shape hits `scripts/mock-higgsfield.ps1 -Op generate_video
  -PromptFile ... -OutFile clips/shot_03_v01.mp4 -DurationS 6 -Film smoke-test`. It renders a real
  placeholder MP4 synchronously via ffmpeg (solid frames burned with the shot ID + a hash of the prompt +
  the duration, plus a tone track), but deliberately reports `"processing"` on the first
  `get_generation_status` poll and only flips to `"completed"` on the second — so the polling loop itself
  gets exercised honestly, not skipped because the mock is instant.
- **`backend: "live"`:** the same call goes to the real Higgsfield MCP tools, spends credits, and takes
  real generation time before `get_generation_status` reports completion.

Every generation and its cost gets logged to `film.json`, whichever backend it ran on.

## P5 — QC

`production/qc-protocol.md` runs `scripts/extract-frames.ps1` on every clip at 1fps — a 6-second clip
yields 6 frames, all of them read, no sampling. Each frame gets checked against:

- **Identity** vs. `references/characters/<slug>/face.png` — fails on a different-person read, not on
  normal lighting/angle variation.
- **Environment continuity** vs. the location plate — architecture, light direction, and genre-lock
  set-dressing all have to hold.
- **Artifacts** — extra/fused fingers, limb clipping, face wobble frame-to-frame, in-frame text.
- **Framing vs. EDL intent** — actual composition within one step of the requested `size`/`angle`.
- **Adjacent-clip continuity** — the camera-discipline rules from `shot-director`'s adjacency block,
  checked mechanically, not just trusted from the shot's intent.

Verdict per clip: **KEEP**, **REGEN** (try again, same shot), or **REWRITE** (the shot itself is
unrenderable — kicked back to `shot-director` for that beat, capped at 2 rounds). The regen budget
defaults to 1.5× total generations (2× for action/multi-character shots); once it's exhausted, P5 keeps
the best take on hand and logs the compromise rather than looping forever.

## P6 — ASSEMBLY

`scripts/assemble.ps1` takes every KEEP clip and `shots/edl.json`'s cut order and produces
`output/<slug>-master.mp4`: normalizes every clip to 1920×1080/24fps/yuv420p/aac-48k-stereo, concatenates
hard cuts in EDL order (v1 has no crossfade/dissolve implementation — anything else in `transition_out`
gets logged and cut hard anyway), applies a symmetric 0.15s audio fade-in/out per clip so the diegetic bed
doesn't pop at cuts without desyncing from the hard-cut video timeline, mixes in `audio/music.mp3` under
the bed at roughly -14dB if the user supplied one, and bookends the film with a title card and a black
tail.

## P7 — DELIVERY and iteration

`output/production-report.md` documents what got made and why: the structure and MICE-thread choices from
P1, the shot decisions and reliability rewrites from P2, generations spent against the P0 estimate, and
every compromise the regen budget forced along the way — each one cited back to the research rule that
justified the original choice.

To iterate, give a targeted note against the finished film: **"redo shot 7 darker."** This doesn't restart
the pipeline — `autopilot/SKILL.md`'s iteration mode resumes from `film.json`, reruns P4 for `shot_07`
alone with the note folded into that shot's prompt, re-runs P5 on just that clip, and re-runs P6's
assembly step. Every other KEEP clip on disk is left untouched.
