# QC Protocol — Automated Clip/Image Verdicts (Autopilot Mode)

This is a **grammar**, not an agent. P5 (QC) applies these rules mechanically to every generated clip and every P3 reference image, producing a verdict with no human in the loop. Every checklist item below is written to be answerable objectively by an agent looking at extracted frames — no "ask the producer" diagnostic step, because there is no producer to ask.

Adapted from the sibling repo's `video-qa/SKILL.md` — cited inline as **[VQA]** — specifically its frame-evidence methodology and drift categories. `video-qa` is built for an interactive session (pause, show evidence, ask the user to diagnose, offer fix paths, wait for a pick) **[VQA, PAUSE-AND-FIX GRAMMAR]**. This grammar keeps the evidence discipline and the category checklist but replaces every interactive decision with a fixed rule, per the failure policy in ARCHITECTURE.md (regen budgets, REWRITE escalation). This file stands alone — it does not require `video-qa` to be installed or read at runtime.

---

## 0. Shot status lifecycle (film.json `shots[].status`)

Every EDL slot's `shots[].status` in `film.json` moves through a small state set as it crosses phases:

- **`PENDING_QC`** — the interim value P4 (GENERATION) writes the moment a clip finishes rendering and before this grammar (P5) has run any checklist against it. A shot sitting at `PENDING_QC` has a clip on disk but no verdict yet.
- **`KEEP`** — §5's verdict tree passed the clip outright, or it won best-take-wins after regen-budget exhaustion (§5/§7).
- **`REGEN`** — pending a regeneration attempt per §5's fix-instruction routing (§6); a transient in-flight state, not a terminal one.
- **`BLOCKED`** — surfaced per §9's image-asset failure path (3 attempts exhausted) or an unresolved clip-level failure escalated outside the regen loop.

`PENDING_QC` never satisfies the P5 gate (§10) on its own — every shot must resolve to `KEEP`, a logged `best-take-wins`, or `BLOCKED` before the gate is satisfied.

---

## 1. Frame extraction (unchanged mechanism, automated invocation)

Before any checklist runs, every clip gets `scripts\extract-frames.ps1` at 1fps **[VQA, FRAME EXTRACTION]**, per ARCHITECTURE.md's script contract:
```
extract-frames.ps1 -Clip clips/shot_NN_vNN.mp4 -OutDir clips/qc/shot_NN_vNN/
```
producing `frame_01.png … frame_NN.png`, one per second of the clip. A 4s clip yields 4 frames, a 10s clip yields 10. **Every frame gets read**, not a sampled subset — autopilot has no context-budget conversation with a human to trade off against, so the triage-vs-thorough tradeoff **[VQA, "Read budget"]** doesn't apply; read all of them.

Reference images from P3 need no extraction — they're QC'd as single stills (§9).

---

## 2. Per-clip checklist — PASS/FAIL, written for objective read

Run in this order. Each item is answerable by comparing frames to a named reference, not by aesthetic judgment.

### 2a. Identity match vs. face anchor
- **Compare** every frame containing the character against `references/characters/<slug>/face.png` (the identity anchor — lead with this panel, not front/rear, per **[VQA, "chest-up face-lock panel is the primary identity anchor"]**).
- **FAIL if:** hair color/length category differs from the anchor; wardrobe element present in the shot's intended look is missing or swapped; skin tone shifts more than a shade across the clip's own frames (within-clip drift, not just clip-vs-anchor); a different bone-structure reads as a different person in ≥1 frame.
- **PASS if:** face, hair, and wardrobe read as the same character in every frame, allowing for normal cinematic variation (lighting, angle, expression) — this grammar inherits **[VQA]**'s candor: obvious drift is reliably caught, subtle sub-degree bone-structure drift is not claimed as measurable. Treat "different person" reads as the FAIL threshold, not "slightly different."

### 2b. Environment continuity vs. plate
- **Compare** background frames against `references/environments/<loc-slug>/wide.png`.
- **FAIL if:** architecture/materials don't read as the same space; light direction or color temperature contradicts the plate with no story-package time-jump justifying it; a set-dressing element the plate establishes as present (per `world.md`'s genre-lock detail) is absent with no scene reason.

### 2c. Artifact scan
- **FAIL if any frame shows:** extra or fused fingers, a hand rendered with anatomically wrong digit count, limb clipping through a solid object, a face that visibly shifts shape frame-to-frame within the same clip ("face wobble"), morphing/melting of any solid object, text rendered in-frame (violates the Last Frame suppression line — `prompt-grammar.md` §1), a second/duplicate partial face or limb.
- This is the objective-easiest category — per **[VQA, "What multi-frame catches"]**, animation artifacts are visible by comparing frame N against frame N+1; a limb that clips through an object at one frame and not the next is a clean FAIL, no ambiguity.

### 2d. Framing vs. EDL match
- **Compare** the clip's actual composition against `edl.json`'s `size` and `angle` for this shot ID.
- **FAIL if:** the rendered framing is more than one step off the `size` ladder (`shot-grammar-directing.md` §1 order: ECU-CU-MCU-MS-MLS-FS-LS/WS-EWS) from what was requested, or the angle register (eye/high/low/dutch) doesn't match and no adjacency exception applies (§4 below covers the intentional-discontinuity case).

### 2e. Duration match
- **FAIL if:** the clip's actual runtime differs from `edl.json`'s `duration_s` by more than ±0.5s, or (for a `fused_sequence` group, `prompt-grammar.md` §7) the internal cut points don't land within ±0.5s of their declared clock positions.

### 2f. Prompt-level conformance scan (text-only — the cheapest, most reliable check)
Read the exact prompt text that produced this clip from `film.json`'s generation log, before or alongside the visual checks. `prompt-grammar.md` §10 already gates this at composition time, but §2f re-verifies on the artifact actually sent to `generate_video` — belt-and-suspenders, since it's pure text comparison with no visual ambiguity **[VQA, "Prompt rule scan... highly reliable because it's not visual judgment"]**:
- **FAIL if:** the prompt contains music/lyric/score/genre language, a real brand name, a character's proper name (as opposed to its `@tag`), or an age word (boy/girl/young/teen/elderly).
- **FAIL if:** any of the ten labeled blocks (`prompt-grammar.md` §1) is missing — a structural regression, not a style choice.
- **FAIL if:** an FOV value appears that isn't on the ladder (`prompt-grammar.md` §3), or is written as mm-only with no degree anchor.
- **Not a violation:** `@tag` element references (`@keeper_ref`, `@lighthouse_plate`) — never flag these as proper names **[VQA, "What's changed with cinema-worldbuilder 3.0"]**.
- **Not a violation (negation carve-out):** the mandatory diegetic Sound Bed line's negation clause — `no music, no dialogue except what is physically spoken in frame` (`prompt-grammar.md` §9), or the silent-capture form `Sound Bed: NONE — fully silent capture` — is compliant. The music/lyric/score/genre FAIL condition above targets AFFIRMATIVE music/lyric/score content actually present in the prompt, never the mandatory negation clause that rules it out.
- **Not a violation (title-line carve-out):** the delivery title line (`**Seedance prompt — Ns**`) sits outside the ten prompt blocks and is not scanned by this check — see `prompt-grammar.md` §1a for why the platform-name ban doesn't apply there.
- A §2f FAIL routes to the same fix path as any composition-gate failure (`prompt-grammar.md` §10) — regenerate the prompt itself, not the clip's rendering; it does not consume the shot's visual-regen budget (§7) since the model never had a fair chance to render a conformant prompt.

### 2g. Audio diegesis (listen check)
- **FAIL if:** the rendered clip's audio track contains music, singing, or a score despite a diegetic-only Sound Bed in the prompt — Seedance occasionally hallucinates this even against explicit instruction **[VQA, "Listen — does Seedance hallucinate music despite a diegetic-only prompt?"]**.
- Treat as a clip-level fix: one regen attempt: if it recurs, fall back to muting the generated audio track in NLE assembly (P6) and relying on the film's separate audio bed — log this as a best-take-wins-style compromise (§8) rather than burning further regen budget on a non-visual issue.

### 2h. Prop / recurring-object consistency (when the shot's `subject` or `framing_notes` names a hero prop)
- **Compare** the prop across frames within the clip and against its introduction shot (or its plate, if it's an environment fixture).
- **FAIL if:** materials, color, or a named distinguishing detail (the "recurring detail" locked at P1/P3 per `research/case-studies-ai-constraints.md` §C1's belt/bandage rule) drifts between frames or from its first appearance.

---

## 3. Reference source for the checklist above

| Checklist item | Compares against |
|---|---|
| Identity (2a) | `references/characters/<slug>/face.png` (primary), `front.png`/`rear.png` (secondary, for wardrobe/silhouette detail not visible in a face-only comparison) |
| Environment (2b) | `references/environments/<loc-slug>/wide.png` |
| Artifact (2c) | No reference needed — internal frame-to-frame consistency only |
| Framing (2d) | `shots/edl.json` shot entry: `size`, `angle` |
| Duration (2e) | `shots/edl.json` shot entry: `duration_s` |
| Prompt conformance (2f) | The exact prompt text in `film.json`'s generation log for this clip |
| Audio diegesis (2g) | The clip's own audio track vs. its Sound Bed prompt text |
| Prop consistency (2h) | This shot's own introduction frame, or the relevant environment plate |

---

## 4. Adjacent-pair checks (run after every clip in a scene has an individual PASS)

Once every clip in a scene individually passes §2, check each adjacent pair (shot N, shot N+1) against `edl.json`'s `adjacency` block:

- **Screen direction:** does shot N+1's character motion/gaze direction agree with `adjacency.screen_direction` as declared on shot N? **FAIL if** the character crosses the axis with no `adjacency`-declared crossing.
- **Size-step legality:** per the 30°-or-one-size-step rule (`shot-grammar-directing.md` §"cut logic"), does the size/angle jump between N and N+1 exceed one ladder step with no adjacency exception? **Special case:** if the *EDL itself* specifies adjacent entries that violate the 30° rule (i.e., the defect is in shot-director's plan, not in what P4 generated), this is not a regenerable clip failure — flag `EDL_DEFECT` in the clip's QC record and continue; P5's gate is not blocked by it, but it surfaces in `production-report.md` for the author of the shot plan.
- **Lighting jump:** does the light source/direction/temperature in shot N+1's frames contradict shot N's, with no story-package time-jump or location change justifying it? Compare each clip's World Plate-driven look, not just a single frame.

---

## 5. Verdict tree

```
For each clip:
  Run §2f FIRST (prompt conformance — cheapest, no visual ambiguity)
  IF §2f FAILED:
    → send back to prompt-grammar.md §10 composition gate, re-generate, does NOT consume
      this shot's visual regen budget (§7) — the model never rendered against a valid prompt
    → re-run from the top on the new clip

  Run §2a–§2e, §2g, §2h (identity, environment, artifact, framing, duration, audio, prop)
  IF all PASS:
    → KEEP
  ELSE IF identity (2a) FAILED or artifact (2c) FAILED:
    → REGEN, fix instruction from §6a
  ELSE IF framing (2d) FAILED:
    → REGEN, fix instruction from §6b
  ELSE IF environment (2b), duration (2e), or prop (2h) FAILED:
    → REGEN, fix instruction from §6c
  ELSE IF audio diegesis (2g) FAILED:
    → one regen attempt (§2g); on recurrence, mute-in-post instead of further REGEN

  On REGEN:
    Attempt count += 1
    IF attempt count > regen budget for this shot (§7):
      → best-take-wins: keep the attempt with fewest unresolved §2 FAILs (ties broken toward
        no identity/artifact FAIL — those categories outrank framing/environment/duration)
      → log compromise (§8)
    ELSE IF this shot has failed the SAME category on 2 consecutive attempts:
      → REWRITE flag to autopilot (shot-director re-expresses this beat's value shift through
        different visible action, per ARCHITECTURE.md's REWRITE loop — capped at 2 rounds/scene)
    ELSE:
      → regenerate with the fix instruction, re-run §2 on the new clip

After every clip in a scene is KEEP or best-take-logged:
  Run §4 adjacent-pair checks
  IF a pair FAILs and is not EDL_DEFECT:
    → REGEN the later shot of the pair (screen-direction/lighting fix, §6d), same budget accounting
```

---

## 6. Fix instructions — which prompt block to change

Every REGEN carries a specific instruction back to `prompt-grammar.md`'s composition rules, not a generic "try again."

**6a. Identity or artifact FAIL:**
- Face/hair/wardrobe drift → tighten Subject Lock: restate the locked identity line (`prompt-grammar.md` §5) plus the lock-down line ("face, hair, and wardrobe identical throughout"), verify `@<slug>_ref` is actually present in the `references` array passed to `generate_video`.
- Face wobble / limb distortion / morphing → shorten `duration_s` to the next lower band on the C8 duration table (`research/case-studies-ai-constraints.md` §C8) and simplify Movement to one dominant action layer (drop secondary environmental motion for this attempt) — motion artifacts compound with clip length and layered motion **[CS §C2, "high-speed motion" avoid-list]**.
- Extra/fused fingers or hand distortion → reframe so hands are out of macro focus (adjust Frame Map's subject occupancy) or, if the shot's story job requires a hand insert, cut duration and hold the hand static rather than in motion **[CS §C2, "Hands in detail"]**.

**6b. Framing FAIL:**
- Adjust Camera Capture's FOV to the correct ladder step (`prompt-grammar.md` §3) for the EDL's `size`.
- Adjust Frame Map's positional language to match the EDL's `angle` (eye/high/low/dutch) if the angle register drifted, not just the size.

**6c. Environment or duration FAIL:**
- Environment drift → re-anchor World Plate's opening sentence more explicitly to `@<loc-slug>_plate`, verify the plate tag is present in `references`, restate the `world_lock` verbatim line (`prompt-grammar.md` §5) if it was dropped.
- Duration drift → correct the runtime value in both the title line and the closing Camera Capture line (`prompt-grammar.md` §7) — this is usually a composition bug (mismatched title/Camera Capture runtime), not a generation-model failure, so it should resolve on one regen.

**6d. Adjacent-pair FAIL:**
- Screen direction → adjust Cross-Frame Rules/Movement direction language on the later shot to agree with the declared `screen_direction`, potentially flipping which side of frame the character enters from.
- Lighting jump → tighten the later shot's World Plate light-source language to explicitly reference the earlier shot's stated light source/direction/temperature.

---

## 7. Regen budget accounting

Per `film.json.budget`: `regen_multiplier` defaults to 1.5×, action shots get 2× **[ARCHITECTURE.md, P5 gate]**. This grammar operationalizes both the per-shot cap and the film-wide pool:

- **Per-shot hard cap:** 2 regenerations (3 total attempts: `_v01`, `_v02`, `_v03`) before the verdict tree forces best-take-wins or REWRITE (§5). Action-tagged shots — `edl.json`'s per-shot `beat_type` field equal to `action` (the controlled enum: `establish | dialogue | reaction | action | suspense | insert | isolation | performance | transition | hero`) — get the same 2-regen cap but pull from the 2× pool share below.
- **Film-wide pool:** `generations_used` tracked in `film.json.log`; total allowed ≈ `est_clips × regen_multiplier` (1.5, or 2.0 if the shot plan is ≥30% `beat_type: action` shots, computed at P0 intake by reading `edl.json`).
- **Priority allocation:** the scene's designated **storytelling shot** (marked in `shot-plan.md` per `shot-grammar-directing.md`'s "Scene climax / the one thing" row) draws from the pool first when it's within 10% of exhaustion — per `research/case-studies-ai-constraints.md` §B3, "budget the hero shot like a hero." Non-storytelling shots with only a framing/environment/duration FAIL (not identity/artifact) get downgraded to best-take-wins early — at 1 regen instead of 2 — once the pool crosses 90% used, to preserve remaining budget for identity/artifact-critical and storytelling shots.
- **Budget exhausted → best-take-wins:** per §5's tiebreak, keep the attempt with fewest unresolved FAILs, identity/artifact-clean beats framing/environment-clean. Log the compromise (§8) regardless of which attempt wins.

---

## 8. Logging a compromise

Every best-take-wins and every `EDL_DEFECT` flag writes an entry to `film.json.log`:
```json
{ "ts": "...", "phase": "P5", "event": "best-take-wins",
  "shot": "shot_07", "kept": "shot_07_v02.mp4",
  "unresolved": ["environment continuity — set-dressing element absent"],
  "attempts": 3, "budget_status": "exhausted" }
```
`production-report.md` (P7) reads this log to produce the "compromises logged" section required by ARCHITECTURE.md's P7 output.

---

## 9. Image QC — for P3 reference legibility

Every image from `image-grammar.md` (face/front/rear, wide/detail plates) gets checked before it's marked usable. No frame extraction needed — single stills.

**Checklist (PASS/FAIL):**
- **Single, legible subject:** exactly one face/figure present, no duplicated or partially-rendered second face/limb.
- **Flat grade intact:** background reads as one uniform gray value corner to corner — **FAIL if** any gradient, hotspot, vignette, or visible seam line is present, or if any shadow is cast onto the backdrop or floor (violates the three-part flat-grade lock in `image-grammar.md` §3).
- **No artifacts:** no fused/extra fingers, no warped jaw or eye asymmetry beyond normal human variation, no melted jewelry/fabric, no rendered text or watermark-like artifacts in frame.
- **Identity marker fidelity:** every identity marker named in the visual-identity paragraph (§`image-grammar.md` §2) — scars, beauty marks, piercings — is present and placed correctly, if the source paragraph specified exact placement.

**Regen budget for images:** up to 3 attempts per reference file before flagging BLOCKED. Images get a tighter allowance than clips per §7 because a bad reference poisons every downstream shot that tags it — "every recurring detail goes in the sheet before it recurs... retrofitting is a regeneration bill" **[CS §C4.6]**. On BLOCKED after 3 attempts: surface to autopilot as an asset-level failure (not a per-shot REWRITE) — the character or location description itself may need simplification by story-director, since three consecutive image failures on the same identity spec suggests the spec is asking for something the model can't hold, not that the prompt composition is wrong.

---

## 10. Gate

Per ARCHITECTURE.md's P5 gate: "every EDL slot has a KEEP clip (or a logged best-effort)." This grammar is satisfied when every shot in `edl.json` has a clip status of `KEEP` or a `best-take-wins` log entry, every reference image is `KEEP` or `BLOCKED` (surfaced), and every adjacent pair has been checked per §4. `EDL_DEFECT` flags do not block the gate — they are informational for `production-report.md`.
