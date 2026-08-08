# CLAUDE.md — Prompt-to-Film workspace guide

This repo turns one prompt into a finished film. The user describes a story; the system writes it, directs
it, generates every shot through Higgsfield's MCP, quality-controls the results, and assembles the final
cut. No human gates by default. The full build contract lives in `ARCHITECTURE.md` — read it before
touching any skill or script; this file is the routing layer on top of it.

## Activation routing

Match the user's phrasing to one of these entry points. Don't guess past this table — if a phrase doesn't
match, ask what they want rather than assuming full-pipeline intent.

| User says something like | Do this |
|---|---|
| "Make me a film/movie/short about…", "make me a music video for…", "make an episode where…", "make me a 60-second film about X" | Read `autopilot/SKILL.md` in full and follow it as operating instructions. It runs P0–P7 end to end. |
| "Redo shot 7 darker", "make the ending sadder", "regenerate the lighthouse plate", any targeted note against an **existing** `films/<slug>/` workspace | Resume via `autopilot/SKILL.md`'s iteration mode — targeted rerun from `film.json`, not a fresh P0. Never restart the whole film for a local note. |
| "Just develop the story for…", "write me a story about…, no shots yet" | Read `story-director/SKILL.md` alone. Produces `story/story-package.md` + character/world files. Stops at P1 — no shot planning, no generation. |
| "Plan the shots for this story", "shot-list `films/<slug>/`" | Read `shot-director/SKILL.md` alone. Requires an existing `story/story-package.md` for that slug. Produces `shots/shot-plan.md` + `shots/edl.json`. Stops at P2. |

If the target `films/<slug>/` doesn't exist yet, run `scripts/new-film.ps1` first (see ARCHITECTURE.md P0
and the script's own comment-based help) — it scaffolds the workspace and seeds `film.json` at
`P0_INTAKE`, defaulting `backend` to `mock`.

## The pipeline at a glance (P0–P7)

Full detail — inputs, outputs, gates — is in `ARCHITECTURE.md` §"Pipeline phases." One line each:

- **P0 — INTAKE:** classify format + runtime, compute scope caps (max characters/locations/MICE threads) and a credit estimate, seed `film.json`.
- **P1 — STORY** (`story-director/SKILL.md`): prompt → full story package — MICE threads, beat sheet, characters, world, scene list, theme.
- **P2 — SHOTS** (`shot-director/SKILL.md`): scene list → shot plan + `edl.json`, filtered through the model's reliability avoid-list.
- **P3 — ASSETS:** generate character/environment reference images (`production/image-grammar.md`), QC them, index Higgsfield character IDs.
- **P4 — GENERATION:** compose one Seedance prompt per EDL entry (`production/prompt-grammar.md`), call `generate_video`, download clips.
- **P5 — QC** (`production/qc-protocol.md`): extract frames at 1fps, verdict every clip KEEP / REGEN / REWRITE, enforce the regen budget.
- **P6 — ASSEMBLY:** `scripts/assemble.ps1` concats KEEP clips, lays the diegetic audio bed, mixes music if supplied, exports the master.
- **P7 — DELIVERY:** write `output/production-report.md` — what was made, why, budget used, compromises, and how to iterate.

## Where everything lives

```
prompt-to-film/
├── CLAUDE.md, README.md, ARCHITECTURE.md
├── research/                  — craft canon (5 digests, read-only)
├── story-director/SKILL.md    — P1
├── shot-director/SKILL.md     — P2
├── autopilot/SKILL.md         — orchestrator, runs P0–P7
├── production/                — prompt-grammar.md, image-grammar.md, qc-protocol.md (grammars, not agents)
├── scripts/                   — new-film.ps1, assemble.ps1, extract-frames.ps1, mock-higgsfield.ps1
├── docs/                      — setup.md, pipeline-walkthrough.md
└── films/<slug>/               — gitignored, one workspace per film
    ├── film.json               — manifest: state machine + artifact index, single source of truth
    ├── story/                  — story-package.md, characters/<name>.md, world.md
    ├── shots/                  — shot-plan.md, edl.json, prompts/shot_NN.md
    ├── references/             — characters/<name>/{face,front,rear}.png, environments/<loc>/*.png
    ├── clips/                  — shot_NN_vNN.mp4, qc/<clip>/frame_NN.png, qc/report.md
    ├── audio/                  — music.mp3 (optional, user-supplied), suno-prompt.md
    └── output/                 — <slug>-master.mp4, production-report.md
```

Every phase reads and writes files in `films/<slug>/`. A run is resumable from `film.json.state` at any
point — that's not a nice-to-have, it's how iteration works (see below).

## Backends — mock vs live

`film.json.backend` is `mock` or `live`, set at scaffold time by `new-film.ps1 -Backend`.

- **`mock`** (default): `scripts/mock-higgsfield.ps1` mimics all five Higgsfield operations
  (`create_character`, `generate_image`, `generate_video`, `get_generation_status`, `list_characters`)
  locally via ffmpeg — instant, deterministic, real placeholder PNGs/MP4s (solid frames burned with the
  shot ID + prompt hash + duration, plus a tone track). Every seam — prompt composition, polling, QC frame
  extraction, assembly — runs identically to live. This is how the system gets exercised without spending
  a credit.
- **`live`**: the real Higgsfield hosted MCP. Requires the connection in `docs/setup.md` (OAuth once) and
  spends the user's plan credits on every `generate_image`/`generate_video` call, at roughly 1.5–2× the
  clip count once regens are counted.

**Credit-safety rule: never switch a film's `backend` from `mock` to `live` silently.** A film scaffolded
as `mock` stays `mock` until the user explicitly says to generate for real (or explicitly passes
`-Backend live` at scaffold time for a fresh film). If asked to "run this for real" against an existing
mock workspace, confirm the switch and the credit exposure before flipping `film.json.backend` — this is
the one place in an otherwise gate-free pipeline where silence is the wrong default, because it's the one
place real money moves.

## The craft canon

`research/` holds five digests — `short-story-craft-mice.md`, `story-structure-film.md`,
`series-episodes-musicvideo.md`, `shot-grammar-directing.md`, `case-studies-ai-constraints.md`. They are
the source of truth for every creative decision rule in this system. `story-director` and `shot-director`
don't improvise craft — every fork in those skills cites the digest section it came from. If a skill's
decision rule and a research file ever disagree, the research file wins and the skill should be corrected,
not worked around.

## Relationship to the sibling repo

`C:\My Stuff\08 Projects & Builds\Claude Code\AI Video Making` (`ai-film-pipeline`) is a **guided human
tour** — an orchestrator that asks questions one at a time, pauses for the user to generate in Higgsfield
by hand, and hands off to a real NLE for the cut. This repo is the **autopilot** built on the same craft
grammars: every confirmation gate in the sibling repo becomes a decision rule or a QC gate here, and P6
does the assembly itself instead of stopping at "you have all the parts." See `ARCHITECTURE.md`
§"Research → component map" for exactly which sibling skill each `production/*.md` grammar was adapted
from.

## Iron rules

These apply everywhere in the pipeline, not just in one phase — violating any of them is a bug, not a
style choice:

- **No names, brands, or age words in any generation prompt.** Characters are described by build,
  coloring, wardrobe, and wear — never a proper name, a real brand/franchise reference, or a number of
  years (`story-director/SKILL.md` §3d5, `production/image-grammar.md`).
- **The EDL is name-free by the same contract.** `edl.json`'s `subject` and `framing_notes` fields use
  role descriptors, never a character's proper name (e.g. "the keeper," not "Elena") — shot-director writes
  the EDL this way from the start, not just at prompt-composition time (`ARCHITECTURE.md` §"edl.json
  (P2 output)").
- **Diegetic audio only, by default.** No score/music unless the story package's music intent says
  otherwise (score mood or song-mapped) or the user supplies `audio/music.mp3` — silence and room tone are
  storytelling tools, not a placeholder (`shot-director/SKILL.md` §5.4).
- **Scope caps are enforced, never silently exceeded.** If a prompt implies more characters/locations/MICE
  threads than the budget allows, `story-director` compresses (merge, imply off-screen, single-location
  adaptation) and logs it — it does not quietly build a bigger film than the budget supports
  (`ARCHITECTURE.md` P0 gate, `story-director/SKILL.md` §4).
- **Never regenerate a KEEP artifact.** Every phase is idempotent against `film.json` — a resumed or
  iterated run only touches what's flagged for regen/rewrite, everything already marked KEEP stays on
  disk untouched (`ARCHITECTURE.md` §Failure policy).
