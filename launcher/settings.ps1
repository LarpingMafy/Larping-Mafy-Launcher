# Shared INI management. No writes on form close or while the game is running.
# Manager settings are bound to the selected build, never the manager directory.
$script:MafyRoot = $null
function Set-MafyRoot([string]$Path) {
    $script:MafyRoot = $Path
    if (-not $Path) {
        $script:MafyData = $null; $script:MafyGraphics = $null; $script:MafyMenu = $null; $script:MafyOptions = $null; $script:MafyGameFile = $null
        return
    }
    $script:MafyData = Join-Path $Path 'data\7952987A'
    $script:MafyGraphics = Join-Path $script:MafyData 'settings.ini'
    $script:MafyMenu = Join-Path $script:MafyData 'menu_style.ini'
    $script:MafyOptions = Join-Path $Path 'options.ini'
    $script:MafyGameFile = Join-Path $Path 'game-dir.txt'
}
function Test-MafyRunning { return [bool](Get-Process -Name larp -ErrorAction SilentlyContinue) }
function Get-MafyIni([string]$Path) {
    $result = @{}
    if (Test-Path -LiteralPath $Path) {
        foreach($line in [IO.File]::ReadAllLines($Path)) {
            if ($line -match '^\s*([a-zA-Z0-9_]+)\s*=\s*(.*?)\s*(?:[;#].*)?$') { $result[$Matches[1]] = $Matches[2] }
        }
    }
    return $result
}
function Set-MafyIni([string]$Path,[hashtable]$Changes,[string]$Section='') {
    if (-not $Changes.Count) { return }
    $dir = Split-Path -Parent $Path
    [void][IO.Directory]::CreateDirectory($dir)
    $text = if(Test-Path -LiteralPath $Path){[IO.File]::ReadAllText($Path)}else{''}
    $lines = New-Object 'System.Collections.Generic.List[string]'
    foreach($line in ($text -split '\r?\n')) { $lines.Add($line) }
    foreach($k in $Changes.Keys) {
        $v = [string]$Changes[$k]
        if($v -match '[\r\n]' -or $k -notmatch '^\w+$'){throw 'Invalid INI value'}
        $found = $false
        $pattern = '^\s*'+[regex]::Escape($k)+'\s*='
        for($i=0;$i -lt $lines.Count;$i++) { if($lines[$i] -match $pattern){$lines[$i] = "$k = $v"; $found=$true} }
        if(-not $found){
            if($Section){
                $idx=-1; for($i=0;$i -lt $lines.Count;$i++){if($lines[$i].Trim() -eq "[$Section]"){$idx=$i;break}}
                if($idx -lt 0){$lines.Add('');$lines.Add("[$Section]");$lines.Add("$k = $v")}
                else{$lines.Insert($idx+1,"$k = $v")}
            }else{$lines.Add("$k = $v")}
        }
    }
    $tmp = "$Path.mafy-$PID.tmp"
    [IO.File]::WriteAllText($tmp,($lines -join "`r`n").TrimEnd()+"`r`n",(New-Object Text.UTF8Encoding($false)))
    try {
        if(Test-Path -LiteralPath $Path){[IO.File]::Replace($tmp,$Path,"$Path.mafy.bak",$true)}else{[IO.File]::Move($tmp,$Path)}
    } finally {if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp -Force}}
}
function Get-MafyOptions {
    $o = @{stream_budget='auto';shader_threads='auto';window_helper='on';fg_guard='on';force_pad='off';crash_diagnostics='off'}
    $read = Get-MafyIni $MafyOptions
    foreach($k in @($o.Keys)){if($read.ContainsKey($k)){$o[$k]=$read[$k]}}
    if($o.stream_budget -notmatch '^(auto|default|[1-9][0-9]{2,3})$'){throw 'Invalid stream_budget in options.ini'}
    if($o.shader_threads -notin 'auto','max','fewer','few'){throw 'Invalid shader_threads in options.ini'}
    foreach($k in 'window_helper','fg_guard','force_pad','crash_diagnostics'){if($o[$k] -notin 'on','off'){throw "Invalid $k in options.ini"}}
    return $o
}
function Initialize-MafySettings {
    if(Test-MafyRunning){return}
    # One-time migration: preserve every explicitly saved F10 selection. Defaults that the old
    # launcher forced are made explicit once, rather than overwritten on every launch.
    $marker = Join-Path $MafyData 'mafy-v1.1-migrated.txt'
    if(Test-Path -LiteralPath $marker){return}
    $g = Get-MafyIni $MafyGraphics
    $defaults = @{resolution='2560x1440';frame_rate='60';upscaler='fsr';upscaler_mode='quality';frame_generator='fsr';frame_generation='off';antilag2='off';lod_scale='1.0'}
    $seed = @{}
    foreach($k in $defaults.Keys){if(-not $g.ContainsKey($k) -or $g[$k] -eq 'default'){$seed[$k]=$defaults[$k]}}
    Set-MafyIni $MafyGraphics $seed
    $m = Get-MafyIni $MafyMenu; $seed = @{}
    $defaults = @{controls='pad';display_mode='borderless';perf_overlay='off';prompts='auto';ds_triggers='on'}
    foreach($k in $defaults.Keys){if(-not $m.ContainsKey($k)){$seed[$k]=$defaults[$k]}}
    if($m.display_mode -eq 'fullscreen'){$seed.display_mode='borderless'} # native mode table contains only windowed/borderless
    Set-MafyIni $MafyMenu $seed
    [IO.File]::WriteAllText($marker,'Settings migration completed. Native files are authoritative.')
}
function Get-MafyGameDir {
    if(Test-Path -LiteralPath $MafyGameFile){return ([IO.File]::ReadAllText($MafyGameFile)).Trim().Trim('"')}
    return ''
}
function Set-MafyGameDir([string]$Path){
    if([string]::IsNullOrWhiteSpace($Path)){throw 'Choose a game folder first.'}
    if(-not ((Test-Path -LiteralPath (Join-Path $Path 'game_scarlett_master.exe') -PathType Leaf) -or (Test-Path -LiteralPath (Join-Path $Path 'game.exe') -PathType Leaf))){throw 'Choose the folder containing game_scarlett_master.exe or game.exe.'}
    [IO.File]::WriteAllText($MafyGameFile,(Resolve-Path -LiteralPath $Path).Path,(New-Object Text.UTF8Encoding($false)))
}

function Write-MafyText([string]$Path,[string]$Text){
 if(Test-MafyRunning){throw 'Close the game before editing settings.'}
 [void][IO.Directory]::CreateDirectory((Split-Path -Parent $Path))
 $tmp="$Path.mafy-$PID.tmp"
 [IO.File]::WriteAllText($tmp,$Text,(New-Object Text.UTF8Encoding($false)))
 try{if(Test-Path -LiteralPath $Path){[IO.File]::Replace($tmp,$Path,"$Path.mafy.bak",$true)}else{[IO.File]::Move($tmp,$Path)}}finally{if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp -Force}}
}
