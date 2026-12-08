# cnf-ports build: the AMD-fixes build (amd-fixes-on-e976492) + switches ported from the cnf-extras package
# (branch cnf-ports). Same translator as the AMD-fixes build, so it shares cache\ and shader-replace\.
# Each switch below can be turned off alone by putting a # in front of its line.
# (branch amd-fixes-on-e976492): bin\larp-amdfix.exe with its own cache\ and bin\shader-replace\
# (saves and settings in data\ are shared).
# Starts the game with the program in this folder, in its window, and waits for it to end. Started by
# series-x.cmd (the game sees an Xbox Series X) and series-s.cmd (which passes -SeriesS); both hand on
# -Intro, which keeps the game's intro video.
#
# The game's folder is read from game-dir.txt (configure.cmd writes it), the frame-rate cap and the
# stream budget from options.ini, both in the package's folder, at each launch. The shader cache, the
# game's saves and settings, and the log stay there too: cache\, data\, logs\play.log (written anew at
# each launch).
param([switch]$Intro, [switch]$SeriesS, [switch]$CpuSample)
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin

$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim().Trim('"')
$title = @('game_scarlett_master.exe', 'game.exe') |
    ForEach-Object { Join-Path $gameDir $_ } |
    Where-Object { Test-Path $_ } |
    Select-Object -First 1
if (-not $title) { throw "no game_scarlett_master.exe or game.exe in ${gameDir}: run configure.cmd again" }

# options.ini: `key = value` lines, `;` starts a comment. A key left out keeps the value below.
$ini = Join-Path $here 'options.ini'
$opt = @{ frame_rate = '60'; stream_budget = 'default'; upscaler_scale = 'default' }
if (Test-Path $ini) {
    foreach ($line in Get-Content $ini) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { throw "${ini}: not an option: $line" }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    throw "${ini}: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])"
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    throw "${ini}: stream_budget is default or a number of MB (as 2000), not $($opt['stream_budget'])"
}
if ($opt['upscaler_scale'] -ne 'default' -and $opt['upscaler_scale'] -notmatch '^(0?\.[0-9]+|1(\.0+)?)$') {
    throw "${ini}: upscaler_scale is default or a number in 0.33..1.0, not $($opt['upscaler_scale'])"
}

# Only these switches: none taken over from the shell this is started in.
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
$env:LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace'
$env:LARP_FRAME_RATE = $opt['frame_rate']
if ($opt['upscaler_scale'] -ne 'default') { $env:LARP_UPSCALER_SCALE = $opt['upscaler_scale'] }
$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
$env:LARP_DS_TRIGGERS = '1'
$env:LARP_PROMPTS = 'auto'
$env:LARP_TRAINER = '1'
$env:LARP_OWNED = '9PN4LLBR8RCH,9PLVSSH8849X'
# Every pipeline the game has drawn before is made at the menu (longer menu load, no freeze
# at world entry while they are loaded one by one).
$env:LARP_PRELOAD_HOT_MAX = 'all'
# --- cnf-extras ports (all off unless set here) ---
# Views of per-frame memory named by a ring, not a shape kept for the run: no shape-table exhaustion
# around minute 8. A line a minute says the counts (gone / gone_verify / differ must stay 0).
$env:LARP_VIEW_SHAPES = '1'
# 128 MiB upload and card heaps made ahead on a worker, so none is made on demand in play.
$env:LARP_HEAP_AHEAD = '1'
# Small title buffer copies made ahead on a worker at view-write time (cnf-extras).
$env:LARP_BUFFER_AHEAD = '1'
# Heap and placed-buffer creations timed; each of 20 ms+ said in the log (report only).
# $env:LARP_HOST_STALL = 'report'
# Guard on the title's 16-bit record-set overflow (checks the game's bytes first; refuses on another build).
$env:LARP_RECSET_GUARD = '1'
$env:LARP_HOOK_CATCH = '1'
# Card waits in 1 s slices: a removed device or a 30 s wait ends the run with a reason instead of hanging.
$env:LARP_CARD_WAIT = '1'
# antilag2-fg test build: Anti-Lag 2 on, also while FSR frame generation runs (AMD SDK end-of-frame and frame-type signals).
$env:LARP_ANTILAG2 = '1'
# A submission's lists sent in groups as each is prepared (about 0.5 ms earlier on the GPU).
$env:LARP_SEND_AS_PREPARED = '1'
# The game's 30 s watchdog fed while one of LARP's own waits is open (never for the game's own hangs).
$env:LARP_FEED_ON_STALL = '1'
# Render and recording threads raised to the job pools' priority (the core-reserve half needs a hybrid CPU).
$env:LARP_RECORD_SIDE = '1'
$env:LARP_RECORD_SIDE_PARTS = 'priority'
# -CpuSample (series-x-fp16-cpusample.cmd): where the processor time goes, by function and thread,
# for 60 s starting 3 min after launch (be in the world, at a spot that runs slow, by then).
# Summary in the log; counts in logs\cpu-sample-fp16.txt.
if ($CpuSample) {
    $env:LARP_CPU_SAMPLE = '250'
    $env:LARP_CPU_SAMPLE_FROM = '180'
    $env:LARP_CPU_SAMPLE_SECONDS = '60'
    $env:LARP_CPU_SAMPLE_OUT = Join-Path (Join-Path $here 'logs') 'cpu-sample.txt'
}
# Optional A/B switches (off by default unless noted):
$env:LARP_FEED_DIRECT = '1'       # #1931 direct-write fed heap over GPU_UPLOAD (needs SAM/ReBAR; falls back to copies without)
# $env:LARP_UNIFORM_LOADS = '1'     # #1001 AMD scalar compute loads (shader-cache change)
# $env:LARP_RESIDENCY_PRIORITY = '0'# #1450 WDDM residency priorities (on by default; Low sysmem tier omitted)
# $env:LARP_FG_CAR_FIX = '0'        # #1784 FSR 4.0.2 FG car disocclusion fix (on by default; also _CAR_SHADOW, _EDGE_FIX)
# $env:LARP_MFG_UNLOCKER = '1'
# $env:LARP_HDR = '1'               # #2046/#2051 HDR10 output (also toggleable in F10)
$env:LARP_WORLD_MENU = '1'          # #2109 F10 World page (weather, time, vehicle spawn, player/vehicle)
$env:LARP_MIP_BIAS = 'auto-soft'  # #2018 AMD FSR formula log2(render/display): -0.585 at quality. NOT '1' (that is +1.0, blurrier)
# $env:LARP_MEM_LOG = '1'           # #2073 10s VRAM breakdown + DXGI budget overrun logging

# --- prewarm (antilag2 test build): the launcher's switches above, then the shader/pipeline prewarm
# instead of the game. Same cache\ and shader-replace\ as series-x-cnf.cmd.
$env:LARP_GAME_DIR = $gameDir
$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'prewarm.log'
Set-Location $here
Write-Host "prewarm with bin\larp.exe, cache $env:LARP_CACHE_DIR"
Write-Host "log:  $log"
$p = Start-Process -FilePath (Join-Path $bin 'larp.exe') -ArgumentList @('prewarm') -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$p.WaitForExit()
Get-Content "$log.err" | Add-Content $log
Remove-Item -LiteralPath "$log.err"
Write-Host "exit $($p.ExitCode)"
exit $p.ExitCode

