# _common.ps1  -  shared helpers for the Prompt-to-Film scripts layer.
# Dot-sourced by every script in this folder. Never run directly.
#
# PowerShell 5.1 gotchas this file exists to paper over (see docs/setup.md if it grows):
#   - "$var:literal" inside a double-quoted string is parsed as a scope-qualified
#     variable ($var:literal -> variable "literal" in scope/drive "var") and silently
#     evaluates to empty string. Always use ${var}:literal instead.
#   - [Math]::Max(0, $someDouble) can silently bind the (Int32,Int32) overload and
#     round $someDouble to the nearest integer before comparing. Never mix int/double
#     literals in [Math]::Max/Min  -  clamp with an explicit if instead.
#   - Passing a bare array with exactly one element as the pipeline input to
#     ConvertTo-Json collapses it to a scalar. Always wrap the whole film.json object
#     (a single object, never a bare array) when converting.
#   - ffmpeg filter argument values that need an escaped colon (e.g. a Windows
#     "C:\..." font path) must contain TWO backslashes before the colon in the
#     PowerShell string ('C\\:/Windows/Fonts/arial.ttf'), not one  -  something in the
#     PowerShell-to-native argv path eats one level of backslash before ffmpeg's
#     filter parser sees it. Verified empirically against ffmpeg 8.1.2 on this box.
#   - Reassigning a PSCustomObject property that was parsed from JSON as an array
#     (e.g. $obj.shots) to a differently-typed collection (a hashtable, an ordered
#     dictionary, etc.) can throw "Argument types do not match"  -  and under some
#     execution contexts that error is silently swallowed, letting the stale
#     pre-assignment value persist all the way to save. Simple `$obj.prop = $newVal`
#     is not safe when $newVal's type differs from what ConvertFrom-Json produced.
#     Recommended pattern: $obj.PSObject.Properties.Remove('prop') then
#     Add-Member -InputObject $obj -NotePropertyName 'prop' -NotePropertyValue $newVal -Force.

Set-StrictMode -Version Latest

$script:CommonScriptRoot = $PSScriptRoot

function Get-RepoRoot {
    (Resolve-Path (Join-Path $script:CommonScriptRoot "..")).Path
}

function Get-FilmsRoot {
    Join-Path (Get-RepoRoot) "films"
}

function Get-FilmDir {
    param([Parameter(Mandatory)][string]$Slug)
    Join-Path (Get-FilmsRoot) $Slug
}

function Get-FilmJsonPath {
    param([Parameter(Mandatory)][string]$Slug)
    Join-Path (Get-FilmDir -Slug $Slug) "film.json"
}

function Read-FilmJson {
    param([Parameter(Mandatory)][string]$Slug)
    $path = Get-FilmJsonPath -Slug $Slug
    if (-not (Test-Path -LiteralPath $path)) {
        throw "film.json not found for slug '$Slug' at $path. Run new-film.ps1 first."
    }
    Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
}

# Data must be a single object (hashtable/[ordered]/PSCustomObject), never a bare array.
function Save-FilmJson {
    param(
        [Parameter(Mandatory)][string]$Slug,
        [Parameter(Mandatory)]$Data
    )
    $path = Get-FilmJsonPath -Slug $Slug
    $json = $Data | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding($true)))
}

# Appends one entry to film.json's log array and returns the mutated object (does not save).
function Add-FilmLogEntry {
    param(
        [Parameter(Mandatory)]$Data,
        [Parameter(Mandatory)][string]$Phase,
        [Parameter(Mandatory)][string]$Event
    )
    $entry = [pscustomobject][ordered]@{
        ts    = (Get-Date).ToUniversalTime().ToString("o")
        phase = $Phase
        event = $Event
    }
    $existing = @()
    if ($null -ne $Data.log) { $existing = @($Data.log) }
    $Data.log = @($existing + $entry)
    return $Data
}

# --- ffmpeg / ffprobe resolution -------------------------------------------------

$script:FfmpegFallback = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-8.1.2-full_build\bin\ffmpeg.exe"
$script:FfprobeFallback = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-8.1.2-full_build\bin\ffprobe.exe"

function Resolve-FfmpegExe {
    $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    if (Test-Path -LiteralPath $script:FfmpegFallback) { return $script:FfmpegFallback }
    throw "ffmpeg not found on PATH and fallback not present at $script:FfmpegFallback. Install via 'winget install Gyan.FFmpeg'."
}

function Resolve-FfprobeExe {
    $cmd = Get-Command ffprobe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    if (Test-Path -LiteralPath $script:FfprobeFallback) { return $script:FfprobeFallback }
    throw "ffprobe not found on PATH and fallback not present at $script:FfprobeFallback. Install via 'winget install Gyan.FFmpeg'."
}

# A Windows font path pre-escaped for use as ffmpeg drawtext fontfile=... (see gotcha note above).
function Get-DrawtextFontFile {
    "C\\:/Windows/Fonts/arial.ttf"
}

# ffprobe helpers -------------------------------------------------------------

function Get-MediaDurationSeconds {
    param([Parameter(Mandatory)][string]$Path)
    $ffprobe = Resolve-FfprobeExe
    $raw = & $ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 -- $Path
    if (-not $raw) { throw "ffprobe returned no duration for $Path" }
    [double]($raw | Select-Object -First 1)
}

# --- hashing / determinism ----------------------------------------------------

function Get-TextSha256Hex {
    param([Parameter(Mandatory)][AllowEmptyString()][string]$Text)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
        $hashBytes = $sha.ComputeHash($bytes)
        -join ($hashBytes | ForEach-Object { $_.ToString("x2") })
    } finally {
        $sha.Dispose()
    }
}

function Get-FileSha256Hex {
    param([Parameter(Mandatory)][string]$Path)
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

# Derives a deterministic mid-tone #RRGGBB (as ffmpeg 0xRRGGBB) from a hash hex string.
function Get-HashColor {
    param([Parameter(Mandatory)][string]$HashHex)
    $r = [Convert]::ToInt32($HashHex.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($HashHex.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($HashHex.Substring(4, 2), 16)
    $r = 40 + ($r % 176)
    $g = 40 + ($g % 176)
    $b = 40 + ($b % 176)
    "0x{0:X2}{1:X2}{2:X2}" -f $r, $g, $b
}

# Derives a deterministic tone frequency (220-880 Hz, roughly a musical octave range) from a hash.
function Get-HashTone {
    param([Parameter(Mandatory)][string]$HashHex)
    $v = [Convert]::ToInt32($HashHex.Substring(6, 4), 16)
    220 + ($v % 660)
}

# Extracts the FIRST element-tag reference (e.g. "@keeper_ref", "@dinosaur-hall_plate")
# found in a prompt file's text, per prompt-grammar.md §5's tag naming convention.
# Used to derive continuity-aware placeholder colors in mock-higgsfield.ps1 so a
# recurring character/location reused across shots gets a recurring base hue instead
# of a fresh hash-of-everything color every time. Returns $null if no tag is present
# (callers fall back to the whole-prompt hash in that case).
function Get-FirstReferenceTag {
    param([AllowEmptyString()][string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return $null }
    $m = [regex]::Match($Text, '@[a-z0-9_-]+')
    if ($m.Success) { return $m.Value }
    return $null
}

# Strips characters that are special to ffmpeg filtergraph/drawtext syntax so burned-in
# text never needs escaping. This is a mock debug overlay, not user-facing typography,
# so lossy sanitization is an acceptable and far more robust tradeoff than fighting
# multi-layer (ffmpeg filter + Windows argv + PowerShell) escaping for arbitrary text.
function Get-SafeOverlayText {
    param(
        [AllowEmptyString()][string]$Text,
        [int]$MaxLength = 70
    )
    if ($null -eq $Text) { $Text = "" }
    $t = $Text -replace '[\r\n]', ' '
    $t = $t -replace "[:'\\%,;\[\]=]", ' '
    $t = $t -replace '\s+', ' '
    $t = $t.Trim()
    if ($t.Length -gt $MaxLength) { $t = $t.Substring(0, $MaxLength) }
    if ([string]::IsNullOrWhiteSpace($t)) { $t = "(no text)" }
    $t
}

function Write-CompactJson {
    param([Parameter(Mandatory)]$Object)
    Write-Output ($Object | ConvertTo-Json -Depth 20 -Compress)
}

function New-Directories {
    param([Parameter(Mandatory)][string[]]$Paths)
    foreach ($p in $Paths) {
        New-Item -ItemType Directory -Force -Path $p | Out-Null
    }
}
