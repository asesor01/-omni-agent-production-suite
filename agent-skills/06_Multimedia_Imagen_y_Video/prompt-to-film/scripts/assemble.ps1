<#
.SYNOPSIS
    Assembles films/<slug>/output/<slug>-master.mp4 from the KEEP clips + EDL
    (ARCHITECTURE.md P6  -  ASSEMBLY).

.DESCRIPTION
    Reads films/<slug>/film.json (for each EDL shot's KEEP clip, via shots[].clip)
    and films/<slug>/shots/edl.json (for cut order + transitions), then:

      1. Validates every EDL shot has a KEEP clip on disk; if not, lists every
         missing slot and exits 1 (nothing is written).
      2. Normalizes each KEEP clip to 1920x1080/24fps/yuv420p/aac-48k-stereo.
      3. Concatenates in EDL order. v1 only implements hard cuts: transition_out
         values other than "hard" are treated as hard and a note is logged (both to
         the console and, per shot, collected into a summary at the end)  -  see the
         "Transition handling" note below.
      4. Audio: each clip's native audio is kept, with a short 0.15s fade-in and
         fade-out baked into every clip during normalization. See "Audio crossfade
         approach" below for why this  -  not a true overlapping crossfade  -  is used.
      5. If films/<slug>/audio/music.mp3 exists, mixes it against the concatenated
         clip bed. The mix is format-conditional (read from film.json's `format`):
           - format == "music-video": song is the PRIMARY track at full volume,
             the clip-native bed is ducked ~-20dB beneath it, and the song is NOT
             trimmed/faded to master length (it plays out in full; shots authored
             with audio:"NONE" are near-silent in the bed anyway, per
             prompt-grammar.md's silent-capture mode).
           - every other format: unchanged v1 behavior  -  music under the bed at
             roughly -14dB, trimmed and faded to master length.
      6. Prepends a 2s black title card (drawtext of the film title, derived from the
         slug) and appends a 1.5s black tail.
      7. Writes films/<slug>/output/<Output|"<slug>-master.mp4">, prints duration + size.

    Audio crossfade approach (documented per the build brief):
    A TRUE overlapping crossfade (ffmpeg's acrossfade filter, or any approach that
    blends the tail of clip N into the head of clip N+1) shortens the audio timeline
    by the overlap duration at every cut. Since v1's video is a hard cut (no visual
    overlap, per spec), an overlapping audio crossfade would desync audio from video
    more and more with every cut. Instead this script applies a symmetric 0.15s
    afade-in/afade-out to EVERY clip's audio during normalization (concat with
    afade in/out, one of the two approaches the build brief explicitly allows). This
    keeps audio and video sample-for-sample aligned with the hard-cut timeline while
    still softening every join so the bed doesn't pop at cuts  -  the practical goal of
    "fuse the bed" without introducing drift.

    Transition handling: EDL shots may specify transition_out other than "hard"  - 
    v1 has no crossfade/dissolve/wipe implementation, so those are treated as hard
    cuts (matching ARCHITECTURE.md P6: "concat per EDL order with specified
    transitions (default hard cuts)"  -  v1 scope only implements the default). Any
    non-hard transition is logged to the console as a compromise, per this build's
    failure-policy pattern of "log and continue" rather than fail the run.

.PARAMETER Film
    The film slug under films/. Required.

.PARAMETER Output
    Output filename (relative to films/<slug>/output/). Defaults to "<slug>-master.mp4".

.EXAMPLE
    .\assemble.ps1 -Film smoke-test
#>
param(
    [Parameter(Mandatory)][string]$Film,
    [string]$Output = ""
)

. (Join-Path $PSScriptRoot "_common.ps1")

function Get-TitleFromSlug {
    param([Parameter(Mandatory)][string]$Slug)
    $words = ($Slug -replace '[-_]', ' ') -split '\s+' | Where-Object { $_ -ne "" }
    $ti = (Get-Culture).TextInfo
    ($words | ForEach-Object { $ti.ToTitleCase($_.ToLowerInvariant()) }) -join ' '
}

function ToFfmpegPath {
    param([Parameter(Mandatory)][string]$Path)
    ($Path -replace '\\', '/')
}

# --- load film.json + edl.json ----------------------------------------------------

$filmDir = Get-FilmDir -Slug $Film
if (-not (Test-Path -LiteralPath $filmDir)) {
    Write-Error "Film '$Film' has no workspace at $filmDir. Run new-film.ps1 first."
    exit 1
}

try {
    $filmJson = Read-FilmJson -Slug $Film
} catch {
    Write-Error $_.Exception.Message
    exit 1
}

$edlPath = Join-Path $filmDir "shots\edl.json"
if (-not (Test-Path -LiteralPath $edlPath -PathType Leaf)) {
    Write-Error "EDL not found: $edlPath (run shot-director / write shots\edl.json first)"
    exit 1
}
$edl = Get-Content -LiteralPath $edlPath -Raw -Encoding UTF8 | ConvertFrom-Json
$edlShots = @($edl.shots)
if ($edlShots.Count -eq 0) {
    Write-Error "EDL at $edlPath has no shots."
    exit 1
}

# index film.json shots by id
$shotIndex = @{}
foreach ($s in @($filmJson.shots)) {
    if ($s.id) { $shotIndex[$s.id] = $s }
}

# --- resolve KEEP clip per EDL shot, collecting every problem -----------------------

$resolvedShots = New-Object System.Collections.Generic.List[object]
$missing = New-Object System.Collections.Generic.List[string]
$nonHardNotes = New-Object System.Collections.Generic.List[string]

foreach ($edlShot in $edlShots) {
    $id = $edlShot.id
    if (-not $shotIndex.ContainsKey($id)) {
        $missing.Add("$id : no entry in film.json shots[]")
        continue
    }
    $shotEntry = $shotIndex[$id]
    $status = $shotEntry.status
    if ($status -ne "KEEP") {
        $missing.Add("$id : status is '$status', not KEEP")
        continue
    }
    if (-not $shotEntry.clip) {
        $missing.Add("$id : no clip path recorded")
        continue
    }
    $clipPath = $shotEntry.clip
    if (-not [System.IO.Path]::IsPathRooted($clipPath)) {
        $clipPath = Join-Path $filmDir $clipPath
    }
    if (-not (Test-Path -LiteralPath $clipPath -PathType Leaf)) {
        $missing.Add("$id : clip file missing on disk ($clipPath)")
        continue
    }

    $transition = "hard"
    if ($edlShot.transition_out) { $transition = $edlShot.transition_out }
    if ($transition -ne "hard") {
        $nonHardNotes.Add("$id : transition_out '$transition' not implemented in v1  -  treated as hard cut")
        $transition = "hard"
    }

    $resolvedShots.Add([pscustomobject][ordered]@{
        id         = $id
        clip       = (Resolve-Path -LiteralPath $clipPath).Path
        transition = $transition
    })
}

if ($missing.Count -gt 0) {
    Write-Error "assemble.ps1: $($missing.Count) EDL slot(s) have no usable KEEP clip:`n$([string]::Join("`n", $missing))"
    exit 1
}

if ($nonHardNotes.Count -gt 0) {
    Write-Host "NOTE: non-hard transitions downgraded to hard cuts (v1 scope):"
    foreach ($n in $nonHardNotes) { Write-Host "  - $n" }
}

# --- work dirs ----------------------------------------------------------------------

$outputDir = Join-Path $filmDir "output"
New-Directories -Paths @($outputDir)
$tmpDir = Join-Path $outputDir ".assemble-tmp"
if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force }
New-Directories -Paths @($tmpDir)

$ffmpeg = Resolve-FfmpegExe
$font = Get-DrawtextFontFile

# --- normalize each KEEP clip (scale/pad/fps + 0.15s audio fade in/out) -------------

Write-Host "Normalizing $($resolvedShots.Count) clip(s)..."
$normPaths = New-Object System.Collections.Generic.List[string]
$i = 0
foreach ($rs in $resolvedShots) {
    $i++
    $durationS = Get-MediaDurationSeconds -Path $rs.clip
    $fadeOutSt = $durationS - 0.15
    if ($fadeOutSt -lt 0) { $fadeOutSt = 0 }

    $normOut = Join-Path $tmpDir ("norm_{0:D3}_{1}.mp4" -f $i, $rs.id)
    $vf = "scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=24"
    $af = "afade=t=in:st=0:d=0.15,afade=t=out:st=${fadeOutSt}:d=0.15"

    & $ffmpeg -hide_banner -loglevel error -y -i $rs.clip -vf $vf -af $af -c:v libx264 -pix_fmt yuv420p -c:a aac -ar 48000 -ac 2 -- $normOut
    if ($LASTEXITCODE -ne 0) {
        Write-Error "ffmpeg normalize failed (exit $LASTEXITCODE) for shot $($rs.id) ($($rs.clip))"
        exit 1
    }
    $normPaths.Add($normOut)
}

# --- title card + tail ----------------------------------------------------------

$title = Get-TitleFromSlug -Slug $Film
$titleSafe = Get-SafeOverlayText -Text $title -MaxLength 60
$titlePath = Join-Path $tmpDir "title_card.mp4"
$tailPath = Join-Path $tmpDir "tail_card.mp4"

$vfTitle = "drawtext=fontfile=${font}:text='$titleSafe':fontcolor=white:fontsize=64:x=(w-text_w)/2:y=(h-text_h)/2"
& $ffmpeg -hide_banner -loglevel error -y -f lavfi -i "color=c=black:s=1920x1080:d=2:r=24" -f lavfi -i "anullsrc=channel_layout=stereo:sample_rate=48000" -vf $vfTitle -map 0:v:0 -map 1:a:0 -c:v libx264 -pix_fmt yuv420p -c:a aac -ar 48000 -ac 2 -t 2 -- $titlePath
if ($LASTEXITCODE -ne 0) {
    Write-Error "ffmpeg failed building title card (exit $LASTEXITCODE)"
    exit 1
}

& $ffmpeg -hide_banner -loglevel error -y -f lavfi -i "color=c=black:s=1920x1080:d=1.5:r=24" -f lavfi -i "anullsrc=channel_layout=stereo:sample_rate=48000" -map 0:v:0 -map 1:a:0 -c:v libx264 -pix_fmt yuv420p -c:a aac -ar 48000 -ac 2 -t 1.5 -- $tailPath
if ($LASTEXITCODE -ne 0) {
    Write-Error "ffmpeg failed building tail card (exit $LASTEXITCODE)"
    exit 1
}

# --- concat (hard cuts, stream copy since every segment shares identical params) ---

$concatListPath = Join-Path $tmpDir "concat_list.txt"
$concatLines = New-Object System.Collections.Generic.List[string]
$concatLines.Add("file '$(ToFfmpegPath $titlePath)'")
foreach ($p in $normPaths) { $concatLines.Add("file '$(ToFfmpegPath $p)'") }
$concatLines.Add("file '$(ToFfmpegPath $tailPath)'")
# Written via .NET, not Out-File, so there is no UTF-8 BOM  -  a BOM before the first
# "file" line makes ffmpeg's concat demuxer reject the whole list as invalid data.
[System.IO.File]::WriteAllText($concatListPath, ($concatLines -join "`n"), (New-Object System.Text.UTF8Encoding($false)))

$bedPath = Join-Path $tmpDir "master_bed.mp4"
& $ffmpeg -hide_banner -loglevel error -y -f concat -safe 0 -i $concatListPath -c copy -- $bedPath
if ($LASTEXITCODE -ne 0) {
    Write-Error "ffmpeg concat failed (exit $LASTEXITCODE)"
    exit 1
}

# --- optional music duck ------------------------------------------------------------

$musicPath = Join-Path $filmDir "audio\music.mp3"
$finalSourcePath = $bedPath
$filmFormat = "$($filmJson.format)"

if (Test-Path -LiteralPath $musicPath -PathType Leaf) {
    $withMusicPath = Join-Path $tmpDir "master_with_music.mp4"

    if ($filmFormat -eq "music-video") {
        Write-Host "Music-video mix: song primary at full volume, clip-native bed ducked ~-20dB beneath: $musicPath"
        # -20dB relative to the song ~= linear gain 0.1 (10^(-20/20) = 0.1). Song is
        # NOT trimmed/faded to the bed's length here (unlike the non-MV branch below)
        # -  it is the primary track and plays out in full; duration=longest so the
        # mix follows whichever of the two input tracks is longer.
        $fc = "[0:a]volume=0.1[bed];" +
              "[1:a]volume=1.0[music];" +
              "[bed][music]amix=inputs=2:duration=longest:dropout_transition=0[aout]"
    } else {
        Write-Host "Ducking music bed under clip audio: $musicPath"
        $masterDur = Get-MediaDurationSeconds -Path $bedPath
        $fadeSt = $masterDur - 1.0
        if ($fadeSt -lt 0) { $fadeSt = 0 }
        # -14dB relative to the bed ~= linear gain 0.2 (10^(-14/20) ~= 0.1995)
        $fc = "[1:a]volume=0.2,atrim=0:${masterDur},asetpts=PTS-STARTPTS,afade=t=out:st=${fadeSt}:d=1[music];" +
              "[0:a][music]amix=inputs=2:duration=first:dropout_transition=0[aout]"
    }

    & $ffmpeg -hide_banner -loglevel error -y -i $bedPath -i $musicPath -filter_complex $fc -map 0:v -map "[aout]" -c:v copy -c:a aac -ar 48000 -ac 2 -- $withMusicPath
    if ($LASTEXITCODE -ne 0) {
        Write-Error "ffmpeg music mix failed (exit $LASTEXITCODE)"
        exit 1
    }
    $finalSourcePath = $withMusicPath
} else {
    Write-Host "No audio/music.mp3 found  -  delivering with diegetic clip audio only (no score)."
}

# --- deliver -------------------------------------------------------------------

if ([string]::IsNullOrWhiteSpace($Output)) {
    $outName = "$Film-master.mp4"
} else {
    $outName = $Output
    if (-not $outName.ToLowerInvariant().EndsWith(".mp4")) { $outName = "$outName.mp4" }
}
$finalPath = Join-Path $outputDir $outName
Copy-Item -LiteralPath $finalSourcePath -Destination $finalPath -Force

Remove-Item -LiteralPath $tmpDir -Recurse -Force

$finalDur = Get-MediaDurationSeconds -Path $finalPath
$finalSizeBytes = (Get-Item -LiteralPath $finalPath).Length
$finalSizeMb = [Math]::Round($finalSizeBytes / 1MB, 2)

Write-Host "Master assembled: $finalPath"
Write-Host "Duration: $([Math]::Round($finalDur, 3))s"
Write-Host "Size: $finalSizeMb MB ($finalSizeBytes bytes)"
exit 0
