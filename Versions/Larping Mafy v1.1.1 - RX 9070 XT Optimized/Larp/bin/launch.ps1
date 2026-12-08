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
param([switch]$Intro, [switch]$SeriesS, [switch]$CpuSample,
      [switch]$OriginalPerformance, [switch]$NoCursorHide, [switch]$Borderless, [switch]$NoWindowHelper)
# RX 9070 XT / Ryzen 5 9600X / 32 GB: original AMD renderer, Jaxe-inspired pacing.
# OriginalPerformance restores the original performance flags for controlled A/B testing.
# NoCursorHide is retained for old shortcuts (no external cursor hiding is used).
# Borderless requests native borderless.
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin
. (Join-Path $here 'launcher\settings.ps1')
if (Test-MafyRunning) { throw 'Larping Mafy is already running. Close it before launching again.' }
Initialize-MafySettings

$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim().Trim('"')
$title = @('game_scarlett_master.exe', 'game.exe') |
    ForEach-Object { Join-Path $gameDir $_ } |
    Where-Object { Test-Path $_ } |
    Select-Object -First 1
if (-not $title) { throw "no game_scarlett_master.exe or game.exe in ${gameDir}: run configure.cmd again" }

# Shared configuration: F10 owns graphics; options.ini holds startup-only tuning.
$opt = Get-MafyOptions
$settings = Get-MafyIni $MafyGraphics
$menu = Get-MafyIni $MafyMenu
if ($OriginalPerformance) { $opt.stream_budget = 'legacy' }
# Only these switches: none taken over from the shell this is started in.
Get-ChildItem env: | Where-Object { $_.Name -like 'LARP_*' } | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
$env:LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace'
# Frame rate, resolution, upscaler and FG are read from settings.ini; no locking env overrides.
# Legacy options.ini values are accepted but never override the F10 quality setting.

$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
# Prompts and adaptive triggers are owned by the F10 startup settings.
$env:LARP_TRAINER = '0'
$mode = if ($menu.ContainsKey('controls') -and $menu.controls -in 'auto','mnk','pad') { $menu.controls } else { 'pad' }
# The native menu_style.ini is the source of truth. No normal env locks.
# Optional legacy pad lock is available if a particular controller still fails.
if ($opt.force_pad -eq 'on') { $mode = 'pad'; $env:LARP_CONTROLS = 'pad' }
if ($mode -eq 'pad') { $env:LARP_MAP_MOUSE = '0' }
$windowMode = if ($Borderless) { 'borderless' } elseif ($menu.ContainsKey('display_mode') -and $menu.display_mode -in 'windowed','borderless') { $menu.display_mode } else { 'borderless' }
if ($Borderless) { $env:LARP_DISPLAY_MODE = 'borderless' }
if ($windowMode -eq 'windowed' -and $settings.borderless -eq 'on') { Set-MafyIni $MafyGraphics @{borderless='off'} }
# Keep LARP_UPSCALER_SCALE, LARP_MATCH_MONITOR and LARP_RESOLUTION unset.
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

# Conservative, reversible gunfight / shader-streaming profile. No foreign DLLs or cache.
if (-not $OriginalPerformance) {
    $env:LARP_D3D12_ADAPTER = 'RX 9070 XT'
    # Jaxe avoids Anti-Lag 2 with FG; this AMD build has an experimental AL2+FG path.
    # Turn it off for the first stability test; FSR FG itself stays user-controlled.
    # F10 owns AL2; the migration seeds off. Keep the experimental AL2+FG path off.
    Remove-Item Env:LARP_ANTILAG2 -ErrorAction SilentlyContinue
    $env:LARP_ANTILAG2_FG = '0'
    # Bound waits for newly encountered, non-lasting graphics pipelines.
    # Some effects can appear late while their pipeline compiles.
    $env:LARP_PIPELINE_WAIT_MS = '4'
    $env:LARP_PIPELINE_DROP_GRACE_MS = '2500'
    # 6 cores / 12 threads: leave room for simulation, audio and render submission.
    $env:LARP_PRELOAD_THREADS = switch ($opt.shader_threads) { 'max' { [string][Environment]::ProcessorCount } 'fewer' { '4' } 'few' { '2' } default { '4' } }
    $env:LARP_DSTORAGE_WORKERS = '3'
    # Avoid keeping every previously drawn PSO resident on a 32 GB machine.
    $env:LARP_PRELOAD_HOT_MAX = '8192'
}
# The renderer already implements these FSR mitigations. Explicit opt-out is available.
# No newer SDK, frame-gen proxy, or unsupported version pin is injected.
if ($opt.fg_guard -eq 'on') {
    $env:LARP_FG_CAR_FIX = '1'; $env:LARP_FG_CAR_SHADOW = '1'
    $env:LARP_FG_EDGE_FIX = '1'; $env:LARP_FG_HUDLESS = '1'
    $env:LARP_FG_PACE_MADE = '1'
}
if ($opt.crash_diagnostics -eq 'on') { $env:LARP_D3D12_DRED = '1' }
# AMD crash override is deliberately not copied from Jaxe: AMD's native default is already on.
# Keep original translator, replacement shaders, and cache ABI.


# Cursor handling is owned by the game window in controller-only mode.
# Never replace Windows system cursors, or hide the desktop pointer from PowerShell.
# Native saved controller mode remains authoritative unless legacy force_pad is selected.

$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'play.log'
Set-Location $here
$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
$budget = $opt.stream_budget
if ($budget -eq 'auto') {
    $savedBudget = $menu['stream_budget']
    $budget = if ($savedBudget -match '^[1-9][0-9]{2,3}$') { $savedBudget } else { '3600' }
}
if ($budget -eq 'legacy') { $budget = if ($SeriesS) { 'default' } else { '6236' } }
if ($budget -ne 'default') { $args_ += @('--stream-budget', $budget) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }
Write-Host "game: $title, as an Xbox Series $(if ($SeriesS) { 'S' } else { 'X' })"
Write-Host "Larping Mafy v1.1.1 | shared F10 graphics | stream budget $budget MB"
Write-Host "log:  $log"
Write-Host "profile: $(if ($OriginalPerformance) { 'Original AMD performance' } else { 'RX 9070 XT smooth' }); display: $windowMode; controls: $mode"
$profileLog = Join-Path $logs 'launch-profile.txt'
Get-ChildItem env: | Where-Object { $_.Name -like 'LARP_*' } | Sort-Object Name |
    ForEach-Object { "$($_.Name)=$($_.Value)" } | Set-Content -LiteralPath $profileLog -Encoding UTF8
$p = Start-Process -FilePath (Join-Path $bin 'larp.exe') -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
# Optional, process-scoped helper: only posts native F9 messages / captures on request.
# No system cursor changes, injection, swapchain changes or always-on-top overlays.
try {
    if (-not $NoWindowHelper -and $opt.window_helper -eq 'on') {
        try {
            Add-Type -Path (Join-Path $here 'launcher\WindowTools.cs') -ReferencedAssemblies 'System.Windows.Forms.dll','System.Drawing.dll','System.dll'
            [Mafy.WindowTools]::Watch($p, 'Larping Mafy v1.1.1 - RX 9070 XT Optimized')
        } catch { Write-Warning "Window tools unavailable: $_" }
    }
    $p.WaitForExit()
} finally { if (-not $p.HasExited) { Write-Host 'Game is still running; no system changes need recovery.' } }
if (Test-Path -LiteralPath "$log.err") { Get-Content -LiteralPath "$log.err" | Add-Content -LiteralPath $log; Remove-Item -LiteralPath "$log.err" }
Write-Host "exit $($p.ExitCode)"
exit $p.ExitCode



