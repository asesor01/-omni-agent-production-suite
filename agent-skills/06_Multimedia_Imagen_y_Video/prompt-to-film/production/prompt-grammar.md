# Prompt Grammar — Seedance Video-Prompt Composition (Autopilot Mode)

This is a **grammar**, not an agent. The autopilot (P4 — GENERATION) applies these rules mechanically to turn one `edl.json` shot entry into one finished Seedance prompt. No confirmation, no pre-prompt check, no tool-choice question — every decision below is a deterministic rule, not a conversation.

Adapted from the sibling repo's `cinema-worldbuilder/SKILL.md` (ten-block grammar, element tags, FOV-degree ladder, write-the-visible, positive phrasing, distributed style) — cited inline as **[CW]**. The consistency-stack mechanics (locked reference + verbatim prefix + adjacent-clip discipline) come from `research/case-studies-ai-constraints.md` §C4 — cited as **[CS]**.

---

## 0. What autopilot mode strips out

`cinema-worldbuilder` is written for a human director in a chat session. This grammar removes everything that assumes a human:

- No "ask the user for tag names" — tags are generated deterministically from story-package slugs (§2).
- No pre-prompt confirmation bullet list — the composed prompt IS the output; P4 calls `generate_video` directly.
- No "wait for the green light" — the QC gate (`qc-protocol.md`) is the checkpoint, not a chat pause.
- No mode-select conversation — mode is inferred from EDL/story-package fields (§6).
- Runtime is never asked — it's read straight from `edl.json.duration_s`.

Everything else — the ten blocks, the FOV ladder, write-the-visible, positive phrasing, distributed style, diegetic-only audio — carries over unchanged **[CW]**.

---

## 1. The ten blocks, unchanged in order

`Scene & Mood → Frame Map → Subject Lock(s) → Cross-Frame Rules → Movement → Last Frame → World Plate → Sound Bed → Capture Realism → Camera Capture` **[CW, Block order]**. One Subject Lock block per character reference. Camera Capture is always last — FOV lock needs bottom position **[CW, FOV DEGREE TABLE]**.

---

## 1a. Title-line carve-out

The delivery title line (`**Seedance prompt — Ns**`, written alongside the composed prompt per §7/§11) sits **outside** the ten blocks above — it is not part of the prompt body sent to `generate_video`. The platform-name ban (§4 — "no platform/tool names ('Higgsfield,' 'Seedance')") applies to the ten blocks only; the title line is exempt, since its own literal text is expected to name the platform by design (`qc-protocol.md` §2f carries the matching carve-out for its conformance scan).

---

## 2. Field-by-field mapping — edl.json + story docs → prompt blocks

| Prompt block | Fed by | Composition rule |
|---|---|---|
| **Scene & Mood** | `beat`, `story_job`, `subject`, the scene's value-shift from `story-package.md` §7 (Scene list) | One or two sentences of observable action — what the beat IS dramatically, converted to physical action per write-the-visible (§4). Never state the `story_job` label itself ("establish who/where") — dramatize it. |
| **Frame Map** | `size`, `angle`, `framing_notes`, count/identity of character refs in `references` | Positions every character reference named in `references` using the shot `angle` (eye/high/low/dutch) for vertical relationship and `framing_notes` for left/center/right + depth. Single-subject shots skip x/y % per **[CW, Frame Map]**. |
| **Subject Lock — @tag** | Character's `references` entries tagged `_ref`, that character's `story/characters/<name>.md` visual-identity paragraph, `subject`/`framing_notes` for shot-specific state | One block per character tag. Pull the locked identity line (§5) verbatim into the identity-anchor sentence, then add only what the reference can't carry — this shot's pose, gaze, contact points, and any state-change (damp, dirty, out of breath) implied by `subject`. Never re-describe wardrobe already in the reference **[CW, Subject Lock / rule 20]**. |
| **Cross-Frame Rules** | 2+ character refs in `references`, `adjacency.screen_direction` | Standard no-swap/no-cross-center/no-depth-change language **[CW, Cross-Frame Rules]**, anchored to the EDL's `screen_direction` so it agrees with the adjacent shot (§7). Omit this block entirely for single-subject shots. |
| **Movement** | `movement`, `duration_s`, `subject` | Four layers in order — character motion (from `movement` + `subject`), micro-motion, environmental motion (from `world.md`'s sensory anchor), camera motion only if not fully covered in Camera Capture **[CW, Movement]**. Speeds in km/h, atmosphere in % — never "fast"/"slowly" **[CW, Write the visible]**. |
| **Last Frame** | The next EDL entry's `adjacency.cut_from`/`framing_notes` (this shot's exit state), or this shot's own beat-closing state if it's the scene's last shot | Exact closing composition + the on-screen-text suppression line, always **[CW, Last Frame]**. |
| **World Plate** | Location reference (`@<loc-slug>_plate` in `references`), `world.md`'s sensory-anchor + genre-lock detail | Anchored to the plate tag; time of day and weather stay identical across every shot sharing that location unless the story-package's beat sheet marks a time jump. |
| **Sound Bed** | `audio` field, verbatim | Diegetic-only, per Mode 1 of **[CW, Sound Bed]**: `Sound Bed: Diegetic only — [audio field content], no music, no dialogue except what is physically spoken in frame.` Never edit the sounds the shot-director already chose — this field is copied, not reinterpreted. |
| **Capture Realism** | Mode (§6), `world.md` weather/atmosphere field | Full four-mechanic block **[CW, Capture Realism]**, wet-sentence included only if `world.md` marks the location wet/humid/rainy; skin sentence dropped if no character refs in this shot (pure environment shot). |
| **Camera Capture** | `size` → FOV (§3), `angle`, `movement`, mode (§6), `duration_s` | Single closing paragraph per the mode's Camera Capture line template **[CW, MODE CAMERA CAPTURE LINES]**, FOV degree from the ladder, runtime = `duration_s`, matching the title line. |

`subject` and `framing_notes` arrive name-free by contract — shot-director's own authoring rule keeps proper names out of these fields before they ever reach composition. This grammar does not need to strip names out of them; it only needs to assert none are present, which the existing §10 pre-generation gate already covers (the "no character names... anywhere in the prompt body" assertion).

---

## 3. Shot-size → FOV-degrees ladder

`edl.json.size` uses the shot-grammar vocabulary (`research/shot-grammar-directing.md` §1: ECU, CU, MCU, MS, MLS, FS, LS/WS, EWS). Map each to the discrete FOV anchor step **[CW, FOV DEGREE TABLE]** — never an off-ladder value:

| EDL `size` | FOV (mm equiv) | Ladder rationale |
|---|---|---|
| EWS | 107° (14–16mm) | "vast interior scale, epic establishing" — matches EWS's "subject small within vast space" |
| LS / WS | 84° (20–24mm) | "full-body group blocking, environmental establish" — matches "full body + surrounding space" |
| FS | 63° (28–35mm) | "observational... doc feel" — full body frame-filling read at reportage distance |
| MLS | 63° (28–35mm) shared with FS, widen to 84° if the beat needs more environment | "walking-alongside" register fits mid-thigh-up physical/genre beats |
| MS | 47° (40–50mm) | "universal medium, dialogue two-shot, waist-up" — literal match to MS's definition |
| MCU | 29° (75–85mm) | "isolated bust, tight dialogue coverage" — matches "chest up" |
| CU | 18° (100–135mm) | "identity-hold close-up, held emotional beat" — matches "full face," "emotion lives" |
| ECU | 12° (180–200mm); drop to 8° for macro/object inserts | "hand insert, object close, jewelry, texture" — matches "eyes, mouth, hands, trigger, object detail" |

`edl.json.angle` (eye/high/low/dutch) never changes the FOV pick — it changes camera position language in Frame Map and Camera Capture, per `research/shot-grammar-directing.md` §"Camera angle & power." Write the FOV in the prompt as `47° (50mm)`, never mm alone, never an interpolated degree **[CW, FOV DEGREE TABLE]**.

**Angle → camera-position phrase (feeds Frame Map + Camera Capture, alongside the FOV pick):**

| EDL `angle` | Frame Map / Camera Capture phrasing |
|---|---|
| `eye` | "camera at eye level with the subject" — the unmarked default, no extra phrase needed |
| `high` | "camera positioned above the subject's eyeline, looking down" — per `shot-grammar-directing.md`'s smallness/vulnerability read |
| `low` | "camera positioned below the subject's eyeline, looking up" — power/dominance read |
| `dutch` | "frame canted [X]° off the horizon line" — state the tilt direction explicitly (screen-left or screen-right down); reserve for the beat types `shot-grammar-directing.md` flags as genuine destabilization, since overuse numbs the effect |

---

## 4. Write-the-visible + positive phrasing + naming rules (carried over unchanged)

- Convert every abstraction in `subject`/`framing_notes` to physical action, a measurable value, or a specific object before it lands in the prompt **[CW, WRITE THE VISIBLE]**. Speed in km/h, atmosphere in % density + meter visibility, scale by stacked-human count, emotion in muscle.
- State what happens, never what shouldn't, except the sanctioned exceptions (on-screen-text suppression, specular-kill phrasing, "no music, no dialogue") **[CW, POSITIVE PHRASING]**.
- No character names, no platform/tool names ("Higgsfield," "Seedance"), no real brand names, no age words (boy/girl/young/teen/elderly) **[CW, Universal rules 9/10/16/22]**. `story/characters/<name>.md` may use a proper name for the autopilot's own bookkeeping; the prompt body only ever uses the visual descriptor + `@tag`.
- English only inside the generated prompt body **[CW, rule 23]**.

---

## 5. Element tags — naming convention + the locked verbatim prefix

**Tag naming (deterministic, no user prompt):**
- Character reference: `@<char-slug>_ref` — slug from the character's entry in `story-package.md` §5, lowercased, hyphens to underscores (`the-keeper` → `@keeper_ref`).
- Location plate: `@<loc-slug>_plate` — same slugging from `world.md`.
- Both tags carry through every shot's `references` array verbatim; P3 asset filenames use the same slug (`references/characters/keeper/face.png` etc.) so the tag-to-file binding never has to be re-derived at generation time.

**Canonical-over-plate rule** carries over unchanged: every character tagged in `references` gets its own Subject Lock even when visible inside the location plate; the plate carries world, the character tag carries identity **[CW, ELEMENT TAGS, Canonical-over-plate rule]**.

**Locked verbatim prompt prefix (the consistency stack).** `research/case-studies-ai-constraints.md` §C4 documents a two-part stack: (1) the image reference anchor, and (2) "a fixed character-description prefix repeated verbatim in every prompt — text redundancy layered on the image anchor, not a substitute" **[CS]**. `cinema-worldbuilder` forbids a top-of-prompt style prefix (distributed style — style lives in its home block) **[CW, DISTRIBUTED STYLE]**. This grammar reconciles the two: the verbatim text is locked, but it is **distributed into its home block**, not prepended as a header.

- `film.json` carries a `production.locked_prefix` object (this grammar's addition to the manifest — not enumerated in the base schema in ARCHITECTURE.md, since production owns this mechanism):
  ```json
  "production": {
    "locked_prefix": {
      "world_lock": "<1-2 verbatim sentences, written once at P1/P3 from world.md's sensory-anchor + genre-lock detail>",
      "characters": {
        "keeper": "<1-2 verbatim sentences, the character's visual-identity paragraph condensed to identity essentials — not wardrobe, wardrobe is the reference's job>"
      }
    }
  }
  ```
- Every Subject Lock block for `@keeper_ref` opens its identity-anchor sentence with `characters.keeper` verbatim, word for word, in every shot across the film — the same redundancy-on-top-of-the-image-anchor **[CS]** the research calls for, just homed correctly per **[CW]**.
- Every World Plate block for a shot at that location opens with `world_lock` verbatim, then adds shot-specific time/weather/action on top.
- **Locked means locked.** P4 never rephrases these lines shot-to-shot, even for word-count trimming — cite `research/case-studies-ai-constraints.md` §C4.2: this is the redundancy that holds identity across independently-generated clips.

---

## 6. Cinema mode selection (deterministic, no conversation)

`cinema-worldbuilder`'s five modes (M1 Narrative, M2 Studio, M3 Action, M4 Performance, M5 Atmospheric) carry lens character, movement register, diffusion, and grade **[CW, MODE-SELECT TABLE]**. Autopilot picks the mode from EDL/story fields — never asks:

| Condition (checked in this order) | Mode |
|---|---|
| Shot has zero character refs in `references` (pure environment/atmosphere) | M5 |
| `world.md` marks the location as a studio/void/clean-set (rare — explicit story-director flag only) | M2 |
| Film `format` = music-video AND beat is a performance/stage beat | M4 |
| `movement` = "handheld and shaky" / beat-type is combat/chase/action fragment (per `shot-grammar-directing.md` §"director cards") | M3 |
| Everything else — the default | M1 |

Multi-shot single-generation sequences that cut between modes write each shot's Camera Capture line inline per shot, never averaged **[CW, STACKING MODES]**.

---

## 7. Duration and cuts from the EDL

**Default: one EDL entry = one prompt = one `generate_video` call**, `duration_s` written into both the title line and the closing Camera Capture line **[CW, RUNTIME & PER-SHOT TIMING]**. This matches the reliability guidance in `research/case-studies-ai-constraints.md` §C3/§C6: most shots are single-subject, single-intention, 2–8s, and one-prompt-one-shot preserves editorial control over the cut point and isolates regeneration risk per shot **[CS §C6]**.

**Timed multi-shot only when the EDL marks a fused sequence.** The base `edl.json` schema in ARCHITECTURE.md does not define a fusion marker; this grammar defines the field shot-director may set to opt a run of shots into one generation: an optional `fused_sequence: "<group_id>"` on consecutive EDL entries that share subject and world (montage beats, action fragments — per **[CS §C6]**, "use multi-cut inside one generation when the cuts share a subject and world... it amortizes cost"). When present:
- All entries sharing a `group_id` compose into **one** prompt using the Cuts & Timing precision scale — timed multishot, each beat declared with its clock position, `HARD CUT` written explicitly **[CW, CUTS & TIMING]**.
- Total runtime = sum of the grouped `duration_s` values, capped at 15s **[CS §C3 hard ceiling]**. If the sum exceeds 15s, P4 treats this as a shot-director defect (not a prompt-composition failure) and falls back to one-prompt-per-entry.
- Absent `fused_sequence`, always default to one-shot-one-prompt.

shot-director owns the decision rule for *when* to set `fused_sequence` on a run of consecutive shots in the first place (see shot-director's own grammar §8/§9) — this grammar only defines the field's shape and how P4 composes across it once set.

---

## 8. Adjacent-clip discipline

`research/case-studies-ai-constraints.md` §C4.3 flags dramatic angle swings between consecutive clips of the same character as an identity-drift risk **[CS]**. This grammar enforces it at composition time, not just at QC time:

- Read `adjacency.size_step` and the previous shot's `angle`. If the jump from the prior shot's angle/size to this shot's would violate the 30° / one-size-step continuity rule (`shot-grammar-directing.md` §"cut logic"), Camera Capture still writes the FOV the EDL specifies — composition doesn't silently override the shot plan — but Frame Map adds an explicit continuity anchor line locking the character's screen position and eyeline direction so the discontinuity reads as an intentional cut, not drift.
- `adjacency.screen_direction` feeds Cross-Frame Rules and Movement identically across the pair of shots it links, so left/right geometry never silently flips.

---

## 9. Sound Bed — the two audio modes

`edl.json.audio` is written by shot-director as a diegetic sound list (Mode 1, the default — see §2's Sound Bed row). One exception carries over from **[CW, Sound Bed / Audio modes]**: if `audio` is explicitly the literal string `"NONE"` (shot-director marks a shot as silent-capture-for-post, e.g. a shot destined to sit entirely under a music-video's song track), compose `Sound Bed: NONE — fully silent capture. Audio will be added separately in post.` instead of the diegetic template. This is the only case where the `audio` field isn't copied verbatim into the diegetic template — every other value routes through Mode 1.

---

## 10. Automated pre-generation check (runs before every `generate_video` call)

`cinema-worldbuilder` closes a human session with a silent PRE-DELIVERY PASS checklist before showing the prompt to the user **[CW, PRE-DELIVERY PASS]**. Autopilot has no user to show it to, so this becomes a hard assertion gate P4 runs against its own composed output before the tool call fires — any failure here is a composition bug, not a generation result, so it doesn't consume regen budget (`qc-protocol.md` §7):

- [ ] All ten blocks present, in order (§1).
- [ ] Every `@tag` listed in `references` appears at least once inside the prompt body.
- [ ] Every character tag has its own Subject Lock block; the locked identity line (§5) opens it verbatim, unedited.
- [ ] World Plate opens with the film's `world_lock` verbatim if this location has one set.
- [ ] FOV is a ladder value (§3), never interpolated; mm is parenthetical, never standalone.
- [ ] Title-line runtime equals Camera Capture runtime equals `edl.json.duration_s` (or the summed `fused_sequence` total, capped at 15s).
- [ ] Sound Bed is diegetic-only (or the explicit silent-capture form, §9) — no music/lyric/score/genre language anywhere in the prompt.
- [ ] No character names, no platform/tool names, no real brand names, no age words anywhere in the prompt body (§4).
- [ ] English only inside the prompt body.
- [ ] Cross-Frame Rules present if 2+ character tags are in `references`; absent if only one.
- [ ] Camera Capture is the single closing paragraph — no doubled camera spec anywhere earlier in the prompt.

A failed assertion sends the prompt back through composition (§1–§8), not through QC — this gate exists precisely so `qc-protocol.md` never has to spend a regeneration diagnosing a bug in prompt assembly rather than in what the model rendered.

---

## 11. Worked example — edl.json entry → finished prompt

**Input, `shots/edl.json`:**
```json
{
  "id": "shot_03", "scene": 1, "beat": "opening image",
  "duration_s": 6, "size": "EWS", "angle": "eye", "movement": "static",
  "subject": "the keeper climbing the spiral stairs toward the lamp room",
  "story_job": "who/where/genre establish",
  "framing_notes": "keeper small against the vast interior of the tower, spiral stair dominates frame, keeper lower third",
  "audio": "footsteps ringing on iron stairs, distant foghorn, wind pressing against the glass — no music",
  "references": ["@keeper_ref", "@lighthouse_plate"],
  "adjacency": { "cut_from": "shot_02", "screen_direction": "L-to-R", "size_step": null },
  "transition_out": "hard"
}
```

**film.json production.locked_prefix (relevant excerpt):**
```json
"world_lock": "A cast-iron spiral stair climbs the full hollow interior of a working lighthouse tower, riveted plates, decades of salt-worn paint.",
"characters": { "keeper": "A weathered figure in a heavy oiled-wool coat, close-cropped grey beard, hands rope-scarred from a lifetime of line work." }
```

**Composed prompt** (mode: M1, per §6 — character present, no action/combat trigger; FOV: 107° per §3, EWS mapped for "vast interior"):

```
Scene & Mood: A lone figure begins the long climb up a hollow iron tower, boots ringing on each rung, the tower's true scale only visible now that a body is inside it to measure against.

Frame Map: @keeper_ref occupies the lower third of frame, small against the spiral stair rising through the full height of the shot, foreground stair rail curving from lower-left toward center, negative space opening upward into the tower's dark hollow core.

Subject Lock — @keeper_ref: A weathered figure in a heavy oiled-wool coat, close-cropped grey beard, hands rope-scarred from a lifetime of line work. Body angled three-quarter to the stair, one hand gripping the iron rail, weight rising onto the lead foot mid-step, gaze fixed upward toward the lamp room landing above, face and coat and posture held identical throughout the climb.

Movement: @keeper_ref climbs at a steady unhurried pace, roughly 3 km/h ascent rate, boot striking iron on each step, free hand trailing the rail without gripping. Coat hem sways with each stride, breath visible as a faint plume in the cold tower air. No wind reaches this interior — the stair and walls hold still, only the climbing figure moves through the frame.

Last Frame: @keeper_ref two-thirds up the visible stair run, still small against the tower's height, one hand reaching for the next rail section, lamp-room light just visible as a pale disc far above. No on-screen text, no captions, no signage typography, no rendered text in the frame.

World Plate: Anchored to @lighthouse_plate — a cast-iron spiral stair climbs the full hollow interior of a working lighthouse tower, riveted plates, decades of salt-worn paint. Pre-dawn light falls only from the lamp room far above, a thin cold wash down the stairwell core, the lower reaches of the tower in deep shadow, thin haze of dust suspended in the shaft, readable to about 15 meters up.

Sound Bed: Diegetic only — footsteps ringing on iron stairs, distant foghorn, wind pressing against the glass, no music, no dialogue except what is physically spoken in frame.

Capture Realism: The climbing figure sits inside real depth — light haze suspended in the air of the stairwell shaft, between camera, subject, and the tower's upper reaches, the lamp-room light at the top rendered softer and lower-contrast than the foreground stair. Skin reads true cinematic matte — zero shine on forehead, nose bridge, cheekbones, no oily sheen despite the physical exertion of the climb, real peach fuzz and soft pore texture at the jaw above the beard line, warmth preserved and natural, never plastic, never AI-rendered. Low-contrast curve — shadows lifted gently holding texture in the tower's dark lower reaches, the lamp-room highlight rolled off softly, nothing clipping to white or crushed to black. All specular highlights surgically removed from skin, coat fabric, and the iron rail, every pixel reading matte and diffuse. Slightly desaturated grade, cold cast, warmth preserved in skin only.

Camera Capture: wide-latitude cinema capture, 107° (15mm) vintage 2x anamorphic character at a wide aperture — oval bokeh, soft frame-edge falloff — light diffusion bloom softening the lamp-room highlight, locked-off static frame at eye level, color-negative daylight film rendition with fine 35mm grain, teal-cold grade with warm skin retained, shallow depth of field, 24fps 180° shutter, 6s.
```

Title line: `**Seedance prompt — 6s**`. Both runtime mentions match (§7). No music, no names, no brand, no age words (§4). `@keeper_ref` and `@lighthouse_plate` both appear inline (§5). FOV picked from the ladder, not interpolated (§3).
