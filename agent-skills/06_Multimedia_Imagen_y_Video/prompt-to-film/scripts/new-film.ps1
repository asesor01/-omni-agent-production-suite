<#
.SYNOPSIS
    Scaffolds films/<slug>/ per ARCHITECTURE.md and seeds film.json at state P0_INTAKE.

.DESCRIPTION
    Creates the full workspace tree for a new film and writes an initial film.json.
    Idempotent: refuses to overwrite an existing film.json for the slug (exit 1).

    Scope-cap seeding note (deviation from a literal reading of ARCHITECTURE.md P0):
    the MICE-length-formula scope computation (max_characters / max_locations /
    mice_threads) described in ARCHITECTURE.md is creative judgement that belongs to
    the story-director skill reading research/short-story-craft-mice.md against the
    actual prompt text. This script has no story understanding, so it seeds a
    conservative deterministic placeholder scope (by runtime bracket only) and relies
    on story-director/autopilot to tighten it during P1. est_clips and the budget
    block ARE computed exactly as specified (runtime / 6s, ceil; regen_multiplier 1.5).

.PARAMETER Slug
    Film workspace folder name under films/. Required.

.PARAMETER Prompt
    The user's original prompt, verbatim. Optional (defaults to empty string; the
    autopilot/story-director can fill this in later via film.json).

.PARAMETER Format
    One of: short-film, music-video, episode, spot, trailer. Defaults to short-film
    (this script does not classify from prompt text  -  that is story-director's job
    per ARCHITECTURE.md; classification requires reading the prompt for genre/intent).

.PARAMETER RuntimeS
    Target runtime in seconds. If omitted, defaults by format per ARCHITECTURE.md P0:
    spot=30, trailer=45, music-video=75, short-film=120, episode=180.

.PARAMETER Backend
    mock or live. Defaults to mock.

.EXAMPLE
    .\new-film.ps1 -Slug the-lighthouse-keeper -Prompt "A keeper waits for a ship that never comes" -Format short-film
#>
param(
    [Parameter(Mandatory)][string]$Slug,
    [string]$Prompt = "",
    [ValidateSet("short-film", "music-video", "episode", "spot", "trailer")]
    [string]$Format = "short-film",
    [int]$RuntimeS = 0,
    [ValidateSet("mock", "live")]
    [string]$Backend = "mock"
)

. (Join-Path $PSScriptRoot "_common.ps1")

if ($Slug -notmatch '^[a-z0-9][a-z0-9\-]*$') {
    Write-Error "Slug '$Slug' must be lowercase alphanumeric with hyphens (e.g. 'the-lighthouse-keeper')."
    exit 1
}

$filmJsonPath = Get-FilmJsonPath -Slug $Slug
if (Test-Path -LiteralPath $filmJsonPath) {
    Write-Host "film.json already exists for slug '$Slug' at $filmJsonPath  -  refusing to overwrite. Delete it manually if you want to start over."
    exit 1
}

if ($RuntimeS -le 0) {
    $RuntimeS = switch ($Format) {
        "spot"          { 30 }
        "trailer"       { 45 }
        "music-video"   { 75 }
        "short-film"    { 120 }
        "episode"       { 180 }
        default         { 120 }
    }
}

# Conservative placeholder scope caps by runtime bracket  -  see header note.
if ($RuntimeS -le 45) {
    $maxCharacters = 1; $maxLocations = 1; $miceThreads = 1
} elseif ($RuntimeS -le 120) {
    $maxCharacters = 2; $maxLocations = 2; $miceThreads = 1
} else {
    $maxCharacters = 3; $maxLocations = 3; $miceThreads = 2
}

$estClips = [Math]::Ceiling($RuntimeS / 6.0)

$filmDir = Get-FilmDir -Slug $Slug
New-Directories -Paths @(
    $filmDir,
    (Join-Path $filmDir "story"),
    (Join-Path $filmDir "story\characters"),
    (Join-Path $filmDir "shots\prompts"),
    (Join-Path $filmDir "references\characters"),
    (Join-Path $filmDir "references\environments"),
    (Join-Path $filmDir "clips\qc"),
    (Join-Path $filmDir "audio"),
    (Join-Path $filmDir "output")
)

$filmData = [pscustomobject][ordered]@{
    slug             = $Slug
    prompt           = $Prompt
    format           = $Format
    runtime_target_s = $RuntimeS
    scope            = [pscustomobject][ordered]@{
        max_characters = $maxCharacters
        max_locations  = $maxLocations
        mice_threads   = $miceThreads
    }
    budget           = [pscustomobject][ordered]@{
        est_clips         = [int]$estClips
        regen_multiplier  = 1.5
        generations_used  = 0
    }
    state            = "P0_INTAKE"
    backend          = $Backend
    checkpoint_mode  = $false
    characters       = @()
    shots            = @()
    log              = @()
}

$filmData = Add-FilmLogEntry -Data $filmData -Phase "P0" -Event "film scaffolded via new-film.ps1 (format=$Format, runtime_target_s=$RuntimeS, backend=$Backend)"

Save-FilmJson -Slug $Slug -Data $filmData

Write-Host "Created films/$Slug/ (format=$Format, runtime_target_s=$RuntimeS, est_clips=$estClips, backend=$Backend)"
Write-Host "film.json: $filmJsonPath"
exit 0
