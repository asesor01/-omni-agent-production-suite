<#
.SYNOPSIS
    Mock Higgsfield MCP backend (ARCHITECTURE.md "Generation backends" / dress rehearsal mode).
    Produces real placeholder PNGs/MP4s via ffmpeg instead of calling the live API.

.DESCRIPTION
    Mimics the five Higgsfield operations locally, in a single subcommand-style script,
    selected via -Op:

      create_character       -Name <n> -Film <slug>
      generate_image          -PromptFile <path> -OutFile <path> -Film <slug>
      generate_video           -PromptFile <path> -OutFile <path> -DurationS <n> -Film <slug>
      get_generation_status  -JobId <id> -Film <slug>

    All state (characters created, jobs in flight) is persisted to
    films/<slug>/mock-state.json so the polling loop and idempotent re-runs behave
    like a real backend across separate script invocations.

    Determinism: every hash (and therefore tone/job_id) is derived from the prompt
    file's content plus the requested OutFile/DurationS, so identical inputs always
    produce identical outputs.

    Continuity-aware placeholder color: the placeholder base color is NOT always
    derived from that same whole-prompt hash. generate_image/generate_video first
    look for the FIRST element-tag reference in the prompt text (regex
    "@[a-z0-9_-]+", e.g. "@keeper_ref" or "@dinosaur-hall_plate", per
    prompt-grammar.md §5's tag naming convention) and, if found, hash JUST that tag
    for the color. This means every clip/image that references the same recurring
    character or location gets the same base hue, even across different OutFile
    paths/prompts  -  a cheap visual continuity signal when eyeballing a mock run.
    Only the color derivation changes; when no tag is present, color falls back to
    the same whole-prompt-plus-OutFile hash used before (still fully deterministic).
    Tone frequency stays per-shot as before (always the whole-prompt hash, tags or
    not) since recurring tone across shots isn't a signal worth encoding here.

    Polling design (deliberate deviation worth documenting): generate_video renders
    the actual placeholder MP4 synchronously and immediately  -  there is no real async
    work to wait on in a mock backend  -  but the job is recorded as "processing" and
    ONLY flips to "completed" on the SECOND (and later) get_generation_status poll for
    that job_id, exactly as specified, so autopilot's polling loop is genuinely
    exercised (a caller that trusts the first poll and downloads immediately would be
    wrong against the real API too).

    All JSON is printed compactly on exactly one line via Write-Output, so callers can
    do `$result = & .\mock-higgsfield.ps1 ... | ConvertFrom-Json`. Every other message
    (progress, errors) goes to Write-Host / Write-Error, not the object pipeline.

.EXAMPLE
    .\mock-higgsfield.ps1 -Op create_character -Name keeper -Film smoke-test
    .\mock-higgsfield.ps1 -Op generate_image -PromptFile shots\prompts\shot_01.md -OutFile references\characters\keeper\anchor.png -Film smoke-test
    .\mock-higgsfield.ps1 -Op generate_video -PromptFile shots\prompts\shot_01.md -OutFile clips\shot_01_v01.mp4 -DurationS 3 -Film smoke-test
    .\mock-higgsfield.ps1 -Op get_generation_status -JobId mock-job-abc123 -Film smoke-test
#>
param(
    [Parameter(Mandatory)]
    [ValidateSet("create_character", "generate_image", "generate_video", "get_generation_status")]
    [string]$Op,

    [Parameter(Mandatory)][string]$Film,

    [string]$Name,
    [string]$PromptFile,
    [string]$OutFile,
    [double]$DurationS = 0,
    [string]$JobId
)

. (Join-Path $PSScriptRoot "_common.ps1")

$filmDir = Get-FilmDir -Slug $Film
if (-not (Test-Path -LiteralPath $filmDir)) {
    Write-Error "Film '$Film' has no workspace at $filmDir. Run new-film.ps1 first."
    exit 1
}

$mockStatePath = Join-Path $filmDir "mock-state.json"

function Read-MockState {
    if (Test-Path -LiteralPath $mockStatePath) {
        $raw = Get-Content -LiteralPath $mockStatePath -Raw -Encoding UTF8
        $obj = $raw | ConvertFrom-Json
    } else {
        $obj = [pscustomobject][ordered]@{ characters = [pscustomobject]@{}; jobs = [pscustomobject]@{} }
    }
    # PSCustomObject doesn't support ContainsKey/hashtable indexing the way we need for
    # dynamic per-id properties, so mirror characters/jobs as ordered hashtables in memory.
    $chars = [ordered]@{}
    if ($obj.characters) {
        foreach ($p in $obj.characters.PSObject.Properties) { $chars[$p.Name] = $p.Value }
    }
    $jobs = [ordered]@{}
    if ($obj.jobs) {
        foreach ($p in $obj.jobs.PSObject.Properties) { $jobs[$p.Name] = $p.Value }
    }
    [pscustomobject]@{ characters = $chars; jobs = $jobs }
}

function Save-MockState {
    param([Parameter(Mandatory)]$State)
    $out = [pscustomobject][ordered]@{
        characters = [pscustomobject]$State.characters
        jobs       = [pscustomobject]$State.jobs
    }
    $json = $out | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($mockStatePath, $json, (New-Object System.Text.UTF8Encoding($true)))
}

function Resolve-OutputPath {
    param([Parameter(Mandatory)][string]$RelOrAbs)
    if ([System.IO.Path]::IsPathRooted($RelOrAbs)) { return $RelOrAbs }
    return (Join-Path $filmDir $RelOrAbs)
}

$font = Get-DrawtextFontFile

switch ($Op) {

    "create_character" {
        if ([string]::IsNullOrWhiteSpace($Name)) {
            Write-Error "create_character requires -Name"
            exit 1
        }
        $state = Read-MockState
        $charId = "mock-char-$Film-$Name"
        $nowIso = (Get-Date).ToUniversalTime().ToString("o")
        $state.characters[$Name] = [pscustomobject][ordered]@{
            id         = $charId
            name       = $Name
            created_at = $nowIso
        }
        Save-MockState -State $state
        Write-CompactJson -Object ([pscustomobject][ordered]@{
            op            = "create_character"
            character_id  = $charId
            name          = $Name
            status        = "completed"
        })
        exit 0
    }

    "generate_image" {
        if ([string]::IsNullOrWhiteSpace($PromptFile) -or [string]::IsNullOrWhiteSpace($OutFile)) {
            Write-Error "generate_image requires -PromptFile and -OutFile"
            exit 1
        }
        if (-not (Test-Path -LiteralPath $PromptFile -PathType Leaf)) {
            Write-Error "PromptFile not found: $PromptFile"
            exit 1
        }
        $promptText = Get-Content -LiteralPath $PromptFile -Raw -Encoding UTF8
        $resolvedOut = Resolve-OutputPath -RelOrAbs $OutFile
        New-Directories -Paths @((Split-Path -Parent $resolvedOut))

        $hashFull = Get-TextSha256Hex -Text ("$promptText|$OutFile")
        $hash12 = $hashFull.Substring(0, 12)
        $refTag = Get-FirstReferenceTag -Text $promptText
        if ($refTag) {
            $color = Get-HashColor -HashHex (Get-TextSha256Hex -Text $refTag)
        } else {
            $color = Get-HashColor -HashHex $hashFull
        }

        $baseName = [System.IO.Path]::GetFileNameWithoutExtension($resolvedOut)
        $t1 = Get-SafeOverlayText -Text "IMAGE $baseName" -MaxLength 70
        $t2 = Get-SafeOverlayText -Text $promptText -MaxLength 60
        $t3 = Get-SafeOverlayText -Text "hash $hash12" -MaxLength 70

        $vf = "drawtext=fontfile=${font}:text='$t1':fontcolor=white:fontsize=28:x=20:y=20:box=1:boxcolor=black@0.5:boxborderw=8," +
              "drawtext=fontfile=${font}:text='$t2':fontcolor=white:fontsize=20:x=20:y=270:box=1:boxcolor=black@0.5:boxborderw=8," +
              "drawtext=fontfile=${font}:text='$t3':fontcolor=yellow:fontsize=18:x=20:y=530:box=1:boxcolor=black@0.5:boxborderw=8"

        $ffmpeg = Resolve-FfmpegExe
        & $ffmpeg -hide_banner -loglevel error -y -f lavfi -i "color=c=${color}:s=1024x576:d=1" -vf $vf -frames:v 1 -update 1 -- $resolvedOut
        if ($LASTEXITCODE -ne 0) {
            Write-Error "ffmpeg failed generating image (exit $LASTEXITCODE): $resolvedOut"
            exit 1
        }

        Write-CompactJson -Object ([pscustomobject][ordered]@{
            op          = "generate_image"
            status      = "completed"
            output      = $resolvedOut
            prompt_file = $PromptFile
            hash        = $hash12
        })
        exit 0
    }

    "generate_video" {
        if ([string]::IsNullOrWhiteSpace($PromptFile) -or [string]::IsNullOrWhiteSpace($OutFile)) {
            Write-Error "generate_video requires -PromptFile and -OutFile"
            exit 1
        }
        if ($DurationS -le 0) {
            Write-Error "generate_video requires -DurationS > 0"
            exit 1
        }
        if (-not (Test-Path -LiteralPath $PromptFile -PathType Leaf)) {
            Write-Error "PromptFile not found: $PromptFile"
            exit 1
        }
        $promptText = Get-Content -LiteralPath $PromptFile -Raw -Encoding UTF8
        $resolvedOut = Resolve-OutputPath -RelOrAbs $OutFile
        New-Directories -Paths @((Split-Path -Parent $resolvedOut))

        $hashFull = Get-TextSha256Hex -Text ("$promptText|$OutFile|$DurationS")
        $hash12 = $hashFull.Substring(0, 12)
        $refTag = Get-FirstReferenceTag -Text $promptText
        if ($refTag) {
            $color = Get-HashColor -HashHex (Get-TextSha256Hex -Text $refTag)
        } else {
            $color = Get-HashColor -HashHex $hashFull
        }
        $tone = Get-HashTone -HashHex $hashFull
        $jobId = "mock-job-$hash12"

        $baseName = [System.IO.Path]::GetFileNameWithoutExtension($resolvedOut)
        $t1 = Get-SafeOverlayText -Text $baseName -MaxLength 70
        $t2 = Get-SafeOverlayText -Text "dur=${DurationS}s" -MaxLength 70
        $t3 = Get-SafeOverlayText -Text "hash $hash12" -MaxLength 70

        $vf = "drawtext=fontfile=${font}:text='$t1':fontcolor=white:fontsize=32:x=20:y=20:box=1:boxcolor=black@0.5:boxborderw=8," +
              "drawtext=fontfile=${font}:text='$t2':fontcolor=white:fontsize=22:x=20:y=300:box=1:boxcolor=black@0.5:boxborderw=8," +
              "drawtext=fontfile=${font}:text='$t3':fontcolor=yellow:fontsize=18:x=20:y=530:box=1:boxcolor=black@0.5:boxborderw=8"

        $ffmpeg = Resolve-FfmpegExe
        & $ffmpeg -hide_banner -loglevel error -y -f lavfi -i "color=c=${color}:s=1024x576:d=${DurationS}:r=24" -f lavfi -i "sine=frequency=${tone}:duration=${DurationS}" -vf $vf -af "volume=0.3" -map 0:v:0 -map 1:a:0 -c:v libx264 -pix_fmt yuv420p -c:a aac -ar 48000 -ac 2 -t $DurationS -- $resolvedOut
        if ($LASTEXITCODE -ne 0) {
            Write-Error "ffmpeg failed generating video (exit $LASTEXITCODE): $resolvedOut"
            exit 1
        }

        $state = Read-MockState
        $nowIso = (Get-Date).ToUniversalTime().ToString("o")
        $state.jobs[$jobId] = [pscustomobject][ordered]@{
            op          = "generate_video"
            status      = "processing"
            polls       = 0
            output      = $resolvedOut
            prompt_file = $PromptFile
            duration_s  = $DurationS
            hash        = $hash12
            film        = $Film
            created_at  = $nowIso
        }
        Save-MockState -State $state

        Write-CompactJson -Object ([pscustomobject][ordered]@{
            op         = "generate_video"
            status     = "processing"
            job_id     = $jobId
            output     = $resolvedOut
            duration_s = $DurationS
            hash       = $hash12
        })
        exit 0
    }

    "get_generation_status" {
        if ([string]::IsNullOrWhiteSpace($JobId)) {
            Write-Error "get_generation_status requires -JobId"
            exit 1
        }
        $state = Read-MockState
        if (-not $state.jobs.Contains($JobId)) {
            Write-Error "Unknown job_id '$JobId' for film '$Film'"
            exit 1
        }
        $job = $state.jobs[$JobId]
        $polls = 0
        if ($job.polls) { $polls = [int]$job.polls }
        $polls += 1
        $status = "processing"
        if ($polls -ge 2) { $status = "completed" }

        $job.polls = $polls
        $job.status = $status
        $state.jobs[$JobId] = $job
        Save-MockState -State $state

        $outputForResponse = $null
        if ($status -eq "completed") { $outputForResponse = $job.output }

        Write-CompactJson -Object ([pscustomobject][ordered]@{
            op     = "get_generation_status"
            job_id = $JobId
            status = $status
            output = $outputForResponse
            polls  = $polls
        })
        exit 0
    }
}
