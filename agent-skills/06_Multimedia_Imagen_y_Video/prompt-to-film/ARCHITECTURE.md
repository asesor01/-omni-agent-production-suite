# Prompt-to-Film — System Architecture

One prompt in, a finished film out. The user describes a story; the system writes it, directs it, generates every shot through Higgsfield's MCP, quality-controls the results, and assembles the final cut. No human gates by default.

This document is the build contract: every component's job, its inputs and outputs, and the research it must be built from.

## Design principles

1. **Craft-grounded.** Every creative decision rule traces to `research/` — the five digests are the canon. Skills embed the decision rules and cite the digest they came from.
2. **Autopilot-first.** The sibling `ai-film-pipeline` repo is a guided tour with human pause points. This system replaces every confirmation gate with a decision rule + QC gate. A `checkpoint` mode exists (show the story package and budget before generating) but defaults OFF.
3. **Reliability-aware directing.** The shot planner treats the model avoid-list (research/case-studies-ai-constraints.md) as physics: it never writes a shot the model probably can't render; it rewrites the beat to carry the same story through renderable means.
4. **Everything is an artifact.** Every phase reads and writes files in the film's workspace. The run is resumable from `film.json` at any point.
5. **Budget is a first-class constraint.** Runtime, character count, location count, and regen allowance are computed at intake (MICE length formula + cost anchors) and enforced downstream.

## Repository layout

```
prompt-to-film/
├── CLAUDE.md                  — workspace guide: activation, routing, run instructions
├── README.md                  — public-facing overview + setup
├── ARCHITECTURE.md            — this file
├── research/                  — craft canon (5 digests; read-only reference)
├── story-director/
│   └── SKILL.md               — prompt → story package
├── shot-director/
│   └── SKILL.md               — story package → shot plan + EDL
├── autopilot/
│   └── SKILL.md               — the orchestrator: runs P0–P7 end to end
├── production/
│   ├── prompt-grammar.md      — Seedance video-prompt composition (autopilot mode)
│   ├── image-grammar.md       — reference/character image composition (autopilot mode)
│   └── qc-protocol.md         — automated clip/image QC + regen decision rules
├── scripts/
│   ├── new-film.ps1           — scaffold films/<slug>/ workspace
│   ├── assemble.ps1           — ffmpeg assembly from EDL (concat, audio, music, titles, export)
│   ├── extract-frames.ps1     — ffmpeg 1fps frame extraction for QC
│   └── mock-higgsfield.ps1    — mock generation backend for dress rehearsals
├── docs/
│   ├── setup.md               — Higgsfield MCP connect, ffmpeg install, credits guidance
│   └── pipeline-walkthrough.md— a narrated end-to-end run
└── films/                     — one workspace per film (gitignored)
    └── <film-slug>/
        ├── film.json          — manifest: state machine + artifact index (schema below)
        ├── story/             — story-package.md, characters/*.md, world.md
        ├── shots/             — shot-plan.md, edl.json, prompts/shot_NN.md
        ├── references/        — characters/<name>/*.png, environments/<loc>/*.png
        ├── clips/             — shot_NN_vNN.mp4 (+ qc/ frame dumps, reports)
        ├── audio/             — music.mp3 (optional user-supplied), suno-prompt.md
        └── output/            — final master + cutdowns + production-report.md
```

## Pipeline phases (the autopilot state machine)

Phase names are the states in `film.json.state`. Each phase: inputs → outputs → gate to advance.

### P0 — INTAKE
- In: the user's prompt (one line to a paragraph), optional flags (runtime, format, music file, checkpoint mode, budget cap).
- Do: classify format (short film / music video / episode / series / trailer / spot) — infer from prompt, don't ask. Set runtime target (default by format: spot 30s, MV = song length or 60–90s standalone, short film 60–180s, episode 2–5min micro-drama shape). Compute scope budget via the MICE length formula translated to screen time (characters + locations tax runtime; see research/short-story-craft-mice.md) and credit estimate (clips ≈ runtime ÷ 6s; generations ≈ clips × 1.5–2.0; see research/case-studies-ai-constraints.md §cost).
- Out: `film.json` seeded with format, runtime, scope caps (max characters, max locations, MICE thread count), credit estimate.
- Gate: scope caps satisfiable (if the prompt inherently demands more than the budget allows, the story-director must compress — never silently exceed).

### P1 — STORY (story-director skill)
- In: intake block of film.json.
- Do: full narrative development per the skill (MICE thread selection + nesting map, format-appropriate beat structure, characters with want/need/arc + attitude shorthand, world/locations, scene list where every scene has a value shift and a "one thing").
- Out: `story/story-package.md` (schema below), `story/characters/<name>.md`, `story/world.md`. `film.json.characters[]` is also seeded here, one entry per character (`name`, `refs: []`, `higgsfield_id: null`) — the identifiers are filled in at P3 once assets are generated.
- Gate: self-check rubric in the skill (threads nest, beats land at % targets, every scene turns, scope caps respected).

### P2 — SHOTS (shot-director skill)
- In: story package.
- Do: scene → beats → shots per the skill (shot size/angle/movement/duration per beat type, coverage discipline, reliability filter, cut logic, audio plan per shot).
- Out: `shots/shot-plan.md` (human-readable rationale), `shots/edl.json` (machine-readable cut list, schema below).
- Gate: every shot passes the avoid-list filter; total runtime within ±10% of target; every scene's storytelling shot designated. On P2 exit, `budget.est_clips` is reset to the actual EDL shot count and the regen pool (generations budgeted off `est_clips × regen_multiplier`) is recomputed from that real count, replacing P0's runtime-based estimate.

### P3 — ASSETS
- In: characters + world docs, shot plan (which references each shot needs).
- Do: for each character: `create_character` (Higgsfield identity) + reference stills via `generate_image` per production/image-grammar.md (3-panel logic: identity anchor face + body/wardrobe). For each location: environment plates. QC each image per qc-protocol (identity legibility, spec match); regenerate failures.
- Out: `references/` populated; film.json asset index with Higgsfield character IDs.
- Gate: every reference the EDL needs exists and passed QC.

### P4 — GENERATION
- In: EDL + prompts + references.
- Do: per shot: compose the video prompt per production/prompt-grammar.md (ten-block grammar, element tags bound to uploaded references, FOV degrees, duration from EDL, diegetic audio direction), call `generate_video`, poll `get_generation_status`, download to `clips/shot_NN_v01.mp4`. Batch respecting rate limits; record every generation + cost in film.json.
- Out: one clip per EDL entry.
- Gate: all shots have at least one completed clip.

### P5 — QC (qc-protocol)
- In: clips + references + EDL intent.
- Do: per clip: extract frames at 1fps (`extract-frames.ps1`), check: character identity vs reference anchor, environment/prop continuity, motion artifacts (limb distortion, face wobble), duration/framing vs EDL intent, adjacent-clip continuity (camera discipline, screen direction). Verdict per clip: KEEP / REGEN(fix) / REWRITE(shot unrenderable — send back to shot-director for that beat). Enforce regen budget (default 1.5× total generations; action shots 2×); when budget exhausted, keep best take and log the compromise.
- Out: `clips/qc/report.md`; film.json clip statuses.
- Gate: every EDL slot has a KEEP clip (or a logged best-effort).

### P6 — ASSEMBLY
- In: KEEP clips, EDL, optional music file, title card.
- Do: `assemble.ps1`: normalize clips (fps/resolution), concat per EDL order with specified transitions (default hard cuts), lay continuous audio bed (clip-native diegetic audio, crossfaded at cuts to fuse them — sound is half the film), overlay music if `audio/music.mp3` exists (else write `audio/suno-prompt.md` for the user and deliver without score) — the mix is format-conditional: for `format: music-video`, the song is primary at full volume and the clip-native audio bed is ducked under it (~-20dB); for every other format, the clip audio bed stays primary and music sits under it (~-14dB), unchanged from the diegetic-first default — title card in/out, export `output/<slug>-master.mp4` (+ vertical cutdown for MV format).
- Out: final deliverables.
- Gate: master file exists, duration within tolerance, audio present.

### P7 — DELIVERY
- Out: `output/production-report.md`: what was made, the story and shot decisions and WHY (cited to research rules), generations used vs budget, compromises logged, and how to iterate ("regenerate shot 7 darker" → targeted P4 rerun).

## Artifact schemas

### film.json (manifest — single source of truth)
```json
{
  "slug": "the-lighthouse-keeper",
  "prompt": "<user's original prompt, verbatim>",
  "format": "short-film",
  "backend": "mock",
  "runtime_target_s": 90,
  "scope": { "max_characters": 2, "max_locations": 2, "mice_threads": 2 },
  "budget": { "est_clips": 15, "regen_multiplier": 1.5, "generations_used": 0 },
  "state": "P4_GENERATION",
  "checkpoint_mode": false,
  "characters": [ { "name": "...", "higgsfield_id": "...", "refs": ["references/characters/..."] } ],
  // shots[].status values: PENDING_QC (interim, set at P4 before P5 runs) → KEEP / REGEN / BLOCKED
  "shots": [ { "id": "shot_03", "status": "KEEP", "clip": "clips/shot_03_v02.mp4", "generations": 2 } ],
  "log": [ { "ts": "...", "phase": "P4", "event": "..." } ]
}
```

`backend` is `mock` or `live`, set at scaffold time (see §"Generation backends" — the credit-safety rule
keys off this exact field name).

### story-package.md (P1 output — sections, all required)
1. Logline & controlling idea (theme stated as McKee controlling idea + counter-idea)
2. Format & structure choice (which beat framework and why — cite the decision rule)
3. MICE thread map (which threads, nesting order, where each opens/closes)
4. Beat sheet (table: beat name | % position | scene | what happens | value shift)
5. Characters (per character: want / need / lie / arc type / attitude shorthand / visual identity paragraph for reference generation)
6. World & locations (per location: sensory anchor detail, genre-lock detail)
7. Scene list (per scene: one-thing, in/out value charge, conflict type matched to open MICE thread, try-fail shape [yes-but / no-and / yes-and / no-but])
8. Music intent (diegetic-only | score mood | song-mapped for MV)

### edl.json (P2 output)
```json
{ "shots": [ {
  "id": "shot_01", "scene": 1, "beat": "opening image",
  "beat_type": "reaction",
  // beat_type enum: establish | dialogue | reaction | action | suspense | insert | isolation | performance | transition | hero
  "duration_s": 6, "size": "EWS", "angle": "eye", "movement": "static",
  "subject": "...", "story_job": "who/where/genre establish",
  "framing_notes": "...", "audio": "waves, distant bell — no music",
  "references": ["@keeper_ref", "@lighthouse_plate"],
  "adjacency": { "cut_from": null, "screen_direction": "L-to-R", "size_step": null },
  "transition_out": "hard" } ] }
```

## Interfaces between skills

- story-director NEVER plans shots. It ends at scene list + value shifts.
- shot-director NEVER rewrites story. If a beat is unrenderable it re-expresses the same value shift through different visible action (its reliability-rewrite duty), or flags REWRITE to autopilot which re-invokes story-director for that scene only.
- autopilot NEVER makes craft decisions itself — it routes, enforces budgets/gates, calls tools, and logs. All creative authority lives in the two director skills + production grammars.
- production/*.md are grammars, not agents: pure composition rules the autopilot applies when writing image/video prompts and judging QC.

## Research → component map

| Component | Built from |
|---|---|
| story-director | short-story-craft-mice.md (threads, try-fail, length formula, openings/endings) + story-structure-film.md (beat frameworks, arcs, theme, runtime→shape rules) + series-episodes-musicvideo.md (episode/MV/season shapes) |
| shot-director | shot-grammar-directing.md (the entire decision system) + case-studies-ai-constraints.md (avoid-list, durations, scene cards) + series-episodes-musicvideo.md (MV beat-sync rules) |
| production/prompt-grammar | sibling repo cinema-worldbuilder v3 grammar (ten blocks, element tags, FOV degrees) adapted: no confirmations, EDL-driven |
| production/image-grammar | sibling repo banana-pro-director v3 (3-panel identity logic, flat grade) adapted: MCP-driven, no host choice |
| production/qc-protocol | sibling repo video-qa (frame extraction, drift categories) adapted: fully automated verdicts + regen budget rules + adjacency checks |

Sibling repo path (read-only source): `C:\My Stuff\08 Projects & Builds\Claude Code\AI Video Making`

## Generation backends

- **Live:** Higgsfield hosted MCP (`claude mcp add --transport http --scope user higgsfield https://mcp.higgsfield.ai/mcp`). Tools: `generate_image`, `generate_video`, `create_character`, `get_generation_status`, `list_characters`. Runs on the user's plan credits; OAuth once.
- **Mock (dress rehearsal):** `scripts/mock-higgsfield.ps1` mimics the same five operations locally — instant "generations" that produce real placeholder MP4s/PNGs via ffmpeg (solid-color frames burned with the shot ID + prompt hash + duration, plus a tone as audio). The autopilot takes a `backend: mock` flag in film.json. Every seam (prompt composition, polling, download paths, QC frame extraction, assembly) runs identically — only the pixels are fake. This is how the system is verified without spending credits.

## Failure policy

- Tool call fails → retry ×2 with backoff, then log and continue queue; shot marked BLOCKED, surfaced in report.
- QC REGEN loop caps at regen budget; then best-take-wins with logged compromise.
- REWRITE loop (shot-director ↔ story-director) caps at 2 rounds per scene; then simplify: fall back to the scene's storytelling shot only (one shot carries the scene).
- Any phase can resume from film.json — idempotent: existing KEEP artifacts are never regenerated.

## Out of scope (v1)

- Voice cloning / ElevenLabs dialogue dubbing (diegetic Seedance audio only; music via user file or Suno prompt handoff)
- Multi-episode batch runs (one film per run; series get a series-bible file and per-episode runs)
- NLE project export (EDL is JSON + the assembled master; no Premiere/Resolve project files)
