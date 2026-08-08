# Prompt-to-Film

Describe a story. Get a finished film.

Every frame below came out of this system from **one sentence**. This was the entire creative input:

> *"A janitor at a natural history museum has secretly been repainting the dinosaur exhibits at night to match what he believes the dinosaurs really looked like. Tonight, the paleontologist who just got hired catches him in the act."*

From that, the system wrote a five-scene story, planned 27 shots, and composed every generation prompt itself. These are frames from its shot plan:

<p align="center"><img src="docs/images/janitor-shot01.jpg" width="800" alt="Shot 01 — the dark museum hall at night, one warm work lamp far across the floor"></p>
<p align="center"><em>Shot 01 — the hall at night. Someone is here after hours.</em></p>

<p align="center"><img src="docs/images/janitor-shot07.jpg" width="800" alt="Shot 07 — the janitor crouched at the dinosaur's feet, brush raised, paint tin open"></p>
<p align="center"><em>Shot 07 — the secret: he repaints the dinosaurs the way he believes they really looked.</em></p>

<p align="center"><img src="docs/images/janitor-shot09.jpg" width="800" alt="Shot 09 — the janitor frozen mid-stroke, eyes locked to camera, caught in a flashlight beam"></p>
<p align="center"><em>Shot 09 — caught. The exact instant the ritual stops being a secret.</em></p>

<p align="center"><img src="docs/images/janitor-shot11.jpg" width="800" alt="Shot 11 — the paleontologist inspects the wet paint stroke by flashlight while the janitor explains himself"></p>
<p align="center"><em>Shot 11 — the confrontation. Her flashlight finds the wet stroke; he starts explaining.</em></p>

<p align="center"><img src="docs/images/janitor-shot27.jpg" width="800" alt="Shot 27 — the same wide hall as shot 01, warm now, the two of them standing together before the repainted dinosaur"></p>
<p align="center"><em>Shot 27 — the mirror ending: same hall as shot 01, warmer now, the secret shared.</em></p>

**Look at the janitor across these frames — same face, same coveralls, no reference image.** Character
consistency here comes purely from the system restating a locked visual-identity paragraph in every prompt
it composes. (On a live run it's stronger still: real reference images plus the video platform's character
identity system.) Full set of stills in [`docs/images/`](docs/images/); each one's generation prompt was
composed by the pipeline from `shots/edl.json` + the character docs — the worked examples in
[`production/prompt-grammar.md`](production/prompt-grammar.md) show exactly how.

---

## Start here — using it is one message

GitHub is built for developers, and it shows. **You can ignore all of it.** The only thing you need is
this link:

```
https://github.com/Gregory-Esman/prompt-to-film
```

Open **Claude Code** (or the Claude desktop app in Cowork mode), start a new session, and paste a message
like:

> *Hey, download this repo https://github.com/Gregory-Esman/prompt-to-film, read CLAUDE.md to get up to speed,
> and then make me a film: a night-shift baker discovers her sourdough starter is older than the
> bakery — and it remembers everything.*

Swap the story for whatever you actually want — a short film, a music video, an episode, a 30-second
spot. Claude clones the repo, reads `CLAUDE.md`, and the autopilot takes it from there: story, shots,
references, generation, QC, and the assembled master, with a production report explaining every choice.

Two things to have ready (full details in [`docs/setup.md`](docs/setup.md)):
- **ffmpeg** (`winget install Gyan.FFmpeg`) — assembly and QC run on it
- **Higgsfield MCP** for real video generation: `claude mcp add --transport http --scope user higgsfield https://mcp.higgsfield.ai/mcp`, sign in once, and generations run on your plan's credits (~$12–20 for a 3-minute film). No Higgsfield yet? Run with the **mock backend** first — the whole pipeline works end to end with placeholder clips, free.

---

Story development, shot direction, generation, quality control, and assembly — all automated, no pauses,
no confirmations, no editing software required. This is an **autopilot**: it makes the same craft
decisions a human director would, from a researched canon of story and shot-grammar rules, and it doesn't
stop to ask permission for any of them. You get a graded master file and a report explaining every
decision it made.

## How it works

The system runs eight phases (P0–P7), each reading and writing files into a per-film workspace under
`films/<slug>/`. Nothing lives only in a chat transcript — every decision is a file you can open and read.

1. **Intake (P0).** Classifies the format (short film, spot, music video, episode, trailer), sets a
   runtime target, and computes a scope budget — how many characters and locations the story can afford at
   this length, and roughly how many generations it'll cost. This isn't a vibe check: it's the MICE-length
   formula from the craft research, translated into a hard cap the rest of the pipeline has to respect.
2. **Story (P1)**, via `story-director/SKILL.md`. Full narrative development: which MICE threads (Milieu /
   Inquiry / Character / Event) the story uses and how they nest, a beat sheet at the right percentage
   targets for the chosen structure (single reversal, abbreviated 3-act, Save the Cat, kishōtenketsu,
   whichever the runtime and tone call for), characters with a want that isn't their need, locations with
   a sensory anchor and a genre-lock detail, a scene-by-scene value-shift table, and a stated theme the
   ending has to prove. Every character's visual identity is written brand-free and age-blind — described
   by build and wear, never a name-brand or a number of years — because that's what the reference-image
   step downstream needs.
3. **Shots (P2)**, via `shot-director/SKILL.md`. Turns that story into an actual shot list: size, angle,
   movement, and duration per beat, chosen from a decision table (not habit), with a designated
   "storytelling shot" per scene that gets the biggest regen budget. Every shot is then run through a
   **reliability filter** — a documented list of things the current generation model renders unreliably
   (3+ interacting characters, fast complex motion, hand macros, big angle swings between adjacent clips of
   the same subject) — and rewritten to carry the same story value through a shot the model can actually
   deliver. Output is `shots/shot-plan.md` (human-readable) and `shots/edl.json` (the machine cut list
   every later phase reads).
4. **Assets (P3).** Generates locked identity references per character (face anchor, front, rear) and
   environment plates per location, using `production/image-grammar.md`. QC'd before anything downstream
   is allowed to reference them.
5. **Generation (P4).** For every EDL entry, `production/prompt-grammar.md` composes a full ten-block
   Seedance video prompt — scene & mood, frame map, subject locks bound to the P3 references, movement,
   sound bed, camera capture with an FOV picked from a fixed ladder — and calls `generate_video`.
6. **QC (P5).** `production/qc-protocol.md` extracts every clip at 1fps and checks identity match against
   the reference anchor, environment continuity, animation artifacts, framing vs. the EDL's intent, and
   adjacent-clip camera discipline. Verdict per clip: **KEEP**, **REGEN**, or **REWRITE** (sent back to
   shot-director if the shot itself is the problem, not the take).
7. **Assembly (P6).** `scripts/assemble.ps1` normalizes every KEEP clip, concatenates them in EDL order,
   builds a continuous diegetic audio bed that fuses the cuts, mixes in your music file if you supplied
   one (or hands you a Suno prompt if you didn't), and exports the graded master.
8. **Delivery (P7).** A production report: what got made, every story and shot decision and *why* — cited
   back to the research file it came from — generations used against budget, any compromises the regen
   budget forced, and exactly how to iterate ("redo shot 7 darker" resumes as a targeted rerun, it doesn't
   restart the film).

## What makes it credible

Every creative rule in this pipeline traces to a cited source, not a hunch. `research/` holds five digests
compiled specifically for this system:

- **`short-story-craft-mice.md`** — the MICE Quotient (Milieu/Inquiry/Character/Event thread structure),
  the length formula that ties scope to runtime, and the nesting rule that keeps a short piece from
  feeling like it "ends, and then ends again."
- **`story-structure-film.md`** — Save the Cat's 15-beat sheet, McKee's scene-value mechanics, character
  arc types (positive change / flat / fall / corruption / disillusionment), and runtime-to-structure
  mapping down to a single-reversal 90-second shape.
- **`series-episodes-musicvideo.md`** — episode cold-opens and act braiding, and song-section-to-narrative
  mapping for music videos.
- **`shot-grammar-directing.md`** — the full shot-size and camera-height psychology table, Walter Murch's
  Rule of Six (the priority order that resolves any conflict between continuity and emotion), and
  conversation/suspense coverage templates.
- **`case-studies-ai-constraints.md`** — scene-breakdown cards from real films, short-film economy rules,
  and the AI-model reliability constraints (the avoid-list, duration bands, regen-cost multipliers) that
  keep the shot plan from writing checks the generator can't cash.

Every decision rule inside `story-director/SKILL.md` and `shot-director/SKILL.md` cites which digest and
section it came from — open either file and you can trace any shot choice back to its source.

## Quickstart

```bash
git clone <this-repo-url> prompt-to-film
cd prompt-to-film
winget install Gyan.FFmpeg
claude mcp add --transport http --scope user higgsfield https://mcp.higgsfield.ai/mcp
claude
```

Then, in the session:

```
make me a 60-second film about a lighthouse keeper who's afraid of the dark
```

Claude Code reads `CLAUDE.md`, routes to `autopilot/SKILL.md`, and runs P0–P7 without stopping. Full
connect/OAuth/troubleshooting detail is in `docs/setup.md`.

**Try it free first.** New films default to `"backend": "mock"` in `film.json` — every phase runs for
real (story, shots, prompt composition, QC, assembly), but generation calls hit
`scripts/mock-higgsfield.ps1` instead of Higgsfield, producing placeholder clips via ffmpeg instead of
spending a credit. It's a full dress rehearsal of the pipeline. Flip to `"backend": "live"` only when
you're ready to spend real credits — see `CLAUDE.md`'s credit-safety rule before doing that against an
existing mock workspace.

## Cost expectations

A 3-minute short film on Higgsfield credits runs roughly **$12–20**, generation cost included. That figure
already assumes the regen buffer: the pipeline plans for ~1.5× generations per kept clip across the film,
and 2× for action fragments or multi-character shots, because that's the real-world regen rate the source
research measured — not an optimistic best case. `film.json.budget` computes and tracks the estimate for
your specific film at intake, and the production report tells you what you actually spent against it.

## Honest limitations (v1)

- **Hard cuts only.** No crossfades, dissolves, or wipes in assembly — every `transition_out` other than
  `"hard"` gets logged as a compromise and cut hard anyway. This is a deliberate v1 scope limit, not a bug.
- **No voice cloning or dialogue dubbing.** Audio is Seedance's diegetic clip-native sound (footsteps,
  wind, foghorns, room tone) plus an optional music track. If you want a score, supply
  `audio/music.mp3` yourself or take the `audio/suno-prompt.md` handoff the pipeline writes for you and
  generate one in Suno — there's no in-pipeline music generation.
- **Model reliability constraints shape what gets written, not just what gets shot.** The shot-director's
  avoid-list (crowd scenes, fast complex motion, hand macros, big angle swings) means some story beats get
  re-expressed through different visible action rather than filmed literally. This is presented as good
  directing (restraint reads as intentional), but it's worth knowing the constraint is there.
- **One film per run.** Series get a series-bible file and per-episode runs, not a batch job — see
  `ARCHITECTURE.md` §"Out of scope."
- **No NLE project export.** You get the EDL as JSON and the assembled master, not a Premiere/Resolve
  project file.

## Lineage & credit

This autopilot is built on top of `ai-film-pipeline` (`C:\My Stuff\08 Projects & Builds\Claude Code\AI
Video Making` locally, sibling repo alongside this one) — a guided, human-paced workflow for the same
Higgsfield/Seedance stack. That repo's two specialist skills, `cinema-worldbuilder` (video-prompt grammar)
and `banana-pro-director` (image-prompt grammar), are themselves built on **Joey**'s (`@acornjoey`)
original work from the AI-built K-pop short *CTRL: Hunters*, released with the note: *"The pipeline is the
actual product... Take them, use them, modify them, build your own off of them. I don't care."* This repo
takes that same spirit one step further — stripping every human confirmation point out of the grammars and
replacing it with a decision rule, so the whole thing runs unattended. `production/prompt-grammar.md`,
`production/image-grammar.md`, and `production/qc-protocol.md` each state exactly which sibling skill they
were adapted from and what was stripped out to make them autopilot-safe.

## License

MIT. See the sibling repo's `LICENSE` for the terms this work inherits — same spirit, same permission to
take it, use it, and build your own off of it.
