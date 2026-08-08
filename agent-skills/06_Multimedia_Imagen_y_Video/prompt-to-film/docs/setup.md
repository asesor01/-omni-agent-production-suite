# Setup

## Prerequisites

- **Claude Code**, or any harness that runs Claude Code skills.
- **ffmpeg**, for frame extraction (P5) and assembly (P6). Install via winget:
  ```
  winget install Gyan.FFmpeg
  ```
  Restart your shell after install so `ffmpeg`/`ffprobe` land on `PATH`. If they still don't resolve, see
  Troubleshooting below — the scripts have a fallback path built in, so a stale `PATH` isn't fatal.
- **git**, to clone this repo.

Nothing else is required to run in mock mode (see below) — you can dress-rehearse the entire pipeline with
just ffmpeg installed and no Higgsfield account at all.

## Connecting Higgsfield MCP (needed for live generation only)

The pipeline talks to Higgsfield through its hosted MCP server. Connect it once, from any shell:

```
claude mcp add --transport http --scope user higgsfield https://mcp.higgsfield.ai/mcp
```

`--scope user` registers it for every project on this machine, not just this repo — you only need to run
this command once, ever, per machine.

**OAuth flow:** the first time a session actually calls a Higgsfield tool, Claude Code opens a browser tab
for you to sign in to your Higgsfield account and authorize the connection. After that first authorization
the token is cached — you won't see the browser prompt again unless it expires or you revoke access from
Higgsfield's side.

**Verifying the tools are visible:** the five Higgsfield operations this pipeline calls are
`create_character`, `generate_image`, `generate_video`, `get_generation_status`, and `list_characters`
(`ARCHITECTURE.md` §"Generation backends"). If a session reports it can't see them, they may be sitting as
**deferred tools** — Claude Code sometimes lists MCP tools by name only until something pulls their full
schema in. Search for them by name before assuming the connection failed; only treat it as a real failure
if the search comes back empty. If it does come back empty, reconnect (`claude mcp add ...` again) or
restart the session — see Troubleshooting.

## Plan and credit guidance

- Higgsfield plans that include **Seedance** (the video model this pipeline's prompt grammar is written
  for — `production/prompt-grammar.md`) are required for P4 — GENERATION to run live. Check your plan
  covers Seedance before starting a live run; a plan without it will fail every `generate_video` call.
- **Live generation spends real credits on every call**, including regenerations. This pipeline is
  designed around that reality rather than pretending it away: P0 computes a credit estimate at intake
  from the runtime and scope (`film.json.budget.est_clips`), and it's built assuming a **1.5–2× regen
  multiplier** — i.e. expect to spend one and a half to two generations for every clip that actually ships,
  because P5's QC rejects a meaningful fraction of first takes by design (that's the point of having QC).
  Don't budget as if every shot lands on the first try.
- The credit-safety rule lives in `CLAUDE.md`: a film scaffolded with `-Backend mock` never gets switched
  to `live` silently. If you want to spend real credits, say so explicitly.

## Mock-mode dry run

You don't need a Higgsfield account, an MCP connection, or any credits to exercise the entire pipeline.
Scaffold a film with the mock backend (the default):

```powershell
.\scripts\new-film.ps1 -Slug smoke-test -Prompt "a lighthouse keeper who's afraid of the dark" -Format short-film -Backend mock
```

Then run the pipeline as normal (via `autopilot/SKILL.md`, or by hand phase-by-phase). Every P3/P4 call
that would hit Higgsfield instead hits `scripts/mock-higgsfield.ps1`, which produces real placeholder
PNGs/MP4s via ffmpeg — solid-color frames burned with the shot ID, a hash of the prompt, and the requested
duration, plus a tone track for audio. The output is deterministic: identical inputs always produce
identical outputs, so a mock run is reproducible for testing.

Every seam this exercises is real: prompt composition, the `create_character` → `generate_image` sequence,
`generate_video` → poll `get_generation_status` → download, frame extraction at 1fps for QC, and the full
`assemble.ps1` concat/audio/title pipeline. Only the pixels are fake. This is how you verify a change to
any skill or grammar file without spending a cent.

## Troubleshooting

**ffmpeg not on PATH.** `scripts/_common.ps1` (dot-sourced by every other script) resolves `ffmpeg` and
`ffprobe` via `Get-Command` first, falling back to a known winget install path if the PATH lookup fails.
If both fail, every script throws a clear error naming the missing binary and the winget command to fix
it — you don't need to debug PATH manually, just run the suggested `winget install Gyan.FFmpeg` and start
a fresh shell.

**MCP tools not visible / calls fail immediately.** Try, in order: (1) search for the tool by name — it
may just be deferred, not missing; (2) re-run the `claude mcp add` command from above — it's safe to run
again; (3) restart the Claude Code session entirely; (4) check you're actually authorized — visit
Higgsfield's connected-apps settings and confirm this machine's connection is still active, since a
revoked or expired token surfaces as tool-call failures, not a clear "please re-auth" message.

**PowerShell 5.1 quirks.** This repo's scripts target PowerShell 5.1 (Windows' built-in version) and
already work around its sharp edges internally — see the header comment in `scripts/_common.ps1` for the
specific gotchas (scope-qualified variable parsing inside strings, `[Math]::Max` overload resolution,
single-element-array collapse in `ConvertTo-Json`, ffmpeg filter-argument backslash escaping). You don't
need to know these to use the scripts; they're documented there in case you're editing the scripts
themselves and hit one.
