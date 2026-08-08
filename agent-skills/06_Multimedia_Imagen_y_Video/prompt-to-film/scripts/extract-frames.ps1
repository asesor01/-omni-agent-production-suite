<#
.SYNOPSIS
    Extracts frames from a clip at a fixed fps for QC review (ARCHITECTURE.md P5).

.PARAMETER Clip
    Path to the source clip (mp4). Required.

.PARAMETER Fps
    Frames per second to extract. Defaults to 1 (per ARCHITECTURE.md P5: "extract frames at 1fps").

.PARAMETER OutDir
    Where to write frame_NNN.png. Defaults to <clip-folder>\qc\<clip-basename>\
    (matches the clips/qc/ layout in ARCHITECTURE.md).

.EXAMPLE
    .\extract-frames.ps1 -Clip "films\smoke-test\clips\shot_01_v01.mp4"
#>
param(
    [Parameter(Mandatory)][string]$Clip,
    [double]$Fps = 1,
    [string]$OutDir = ""
)

. (Join-Path $PSScriptRoot "_common.ps1")

if (-not (Test-Path -LiteralPath $Clip -PathType Leaf)) {
    Write-Error "Clip not found: $Clip"
    exit 1
}

$clipFull = (Resolve-Path -LiteralPath $Clip).Path
$clipFolder = Split-Path -Parent $clipFull
$clipBaseName = [System.IO.Path]::GetFileNameWithoutExtension($clipFull)

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $clipFolder "qc\$clipBaseName"
}
New-Directories -Paths @($OutDir)

$ffmpeg = Resolve-FfmpegExe

try {
    $durationS = Get-MediaDurationSeconds -Path $clipFull
} catch {
    Write-Error "Failed to read clip duration via ffprobe: $($_.Exception.Message)"
    exit 1
}

$framePattern = Join-Path $OutDir "frame_%03d.png"
$vf = "fps=$Fps"

& $ffmpeg -hide_banner -loglevel error -y -i $clipFull -vf $vf -- $framePattern
$exitCode = $LASTEXITCODE

if ($exitCode -ne 0) {
    Write-Error "ffmpeg frame extraction failed (exit $exitCode) for $clipFull"
    exit 1
}

$frameCount = @(Get-ChildItem -LiteralPath $OutDir -Filter "frame_*.png" -File).Count

Write-Host "Clip: $clipFull"
Write-Host "Duration: $([Math]::Round($durationS, 3))s"
Write-Host "Fps: $Fps"
Write-Host "Frames extracted: $frameCount"
Write-Host "OutDir: $OutDir"
exit 0
