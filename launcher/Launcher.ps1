# Larping Mafy v1.1 - Windows PowerShell 5.1 / WPF. No network downloads.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Windows.Forms
. (Join-Path $PSScriptRoot 'settings.ps1')
$script:ManagerRoot = Split-Path -Parent $PSScriptRoot
$script:VersionsRoot = Join-Path $script:ManagerRoot 'Versions'
$script:SelectionFile = Join-Path $script:ManagerRoot 'selected-version.txt'
$script:SelectedBuild = $null
$script:Compatible = $false
$script:VersionLoading = $false
$script:KnownSettingsHash = '96756641a280bcbaa4febb1f8598ba7ba9222a72d331cc49174170b847c5d9f2'
[void][IO.Directory]::CreateDirectory($script:VersionsRoot)
$script:launchProc = $null
$script:running = $false
$script:loading = $false
$script:dirty = @{}
$script:fields = @{}
$script:editorFile = $null
$script:editorOriginal = $null
$script:editorDirty = $false
$script:editorLoaded = $false
$xml = [xml][IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Main.xaml'))
$reader = New-Object System.Xml.XmlNodeReader $xml
$win = [Windows.Markup.XamlReader]::Load($reader)
function UI([string]$name) { $win.FindName($name) }
function Say([string]$message) { (UI 'Status').Text = $message }
function Alert([string]$message) { [void][Windows.MessageBox]::Show($win,$message,'Larping Mafy','OK','Information') }
function Confirm([string]$message) { return ([Windows.MessageBox]::Show($win,$message,'Larping Mafy','YesNo','Question') -eq 'Yes') }
function Try-Ui([scriptblock]$action) { try { & $action } catch { Say $_.Exception.Message; Alert $_.Exception.Message } }
function Load-Art([string]$name,[string]$file) {
 $bmp = New-Object Windows.Media.Imaging.BitmapImage
 $bmp.BeginInit(); $bmp.CacheOption='OnLoad'; $bmp.UriSource=[Uri]::new((Join-Path $PSScriptRoot "assets\$file")); $bmp.EndInit(); $bmp.Freeze()
 (UI $name).Source=$bmp
}
Load-Art 'Logo' 'monkey.png'; Load-Art 'HeroMonkey' 'monkey.png'; Load-Art 'HeroBg' 'sunset.png'; Load-Art 'SidebarBrand' 'title-sidebar.png'; Load-Art 'HeroBrand' 'title-hero.png'
$win.Icon=(UI 'Logo').Source
function Field([string]$hostName,[string]$group,[string]$key,[string]$label,[string[]]$choices,[string]$description) {
 $panel=New-Object Windows.Controls.StackPanel; $panel.Margin='0,0,15,14'
 $t=New-Object Windows.Controls.TextBlock; $t.Text=$label; $t.FontWeight='SemiBold'; $t.Margin='0,0,0,5'; [void]$panel.Children.Add($t)
 $cb=New-Object Windows.Controls.ComboBox; $cb.IsEditable=$false; $cb.Tag="$group/$key"; foreach($v in $choices){[void]$cb.Items.Add($v)}
 $cb.Add_SelectionChanged({param($sender,$eventArgs) if(-not $script:loading -and $null -ne $sender.SelectedItem){$script:dirty[[string]$sender.Tag]=[string]$sender.SelectedItem; Say 'Unsaved changes'}})
 [void]$panel.Children.Add($cb)
 $d=New-Object Windows.Controls.TextBlock; $d.Text=$description; $d.Foreground=[Windows.Media.BrushConverter]::new().ConvertFromString('#BBAFC9'); $d.FontSize=12; [void]$panel.Children.Add($d)
 [void](UI $hostName).Children.Add($panel); $script:fields["$group/$key"]=$cb
}
Field 'GraphicsFields' 'g' 'resolution' 'Output resolution' @('default','1920x1080','2560x1440','3440x1440','3840x2160') 'Physical output, independent of upscaling.'
Field 'GraphicsFields' 'g' 'frame_rate' 'Real FPS target' @('default','30','40','60','120','240') 'Native game clock target; true uncapped is not supported by this AMD engine.'
Field 'GraphicsFields' 'g' 'upscaler' 'Upscaler' @('default','fsr','off') 'FSR on the original AMD renderer.'
Field 'GraphicsFields' 'g' 'upscaler_mode' 'Upscaling quality' @('default','native','ultra quality','quality','balanced','performance','ultra performance') 'Render scale. Native F10 remains editable.'
Field 'GraphicsFields' 'g' 'frame_generator' 'Frame generator' @('default','fsr','mvfg') 'FSR recommended on RX 9070 XT.'
Field 'GraphicsFields' 'g' 'frame_generation' 'Frame generation' @('default','off','2x') '2x inserts one synthetic frame per real frame.'
Field 'GraphicsFields' 'g' 'lod_scale' 'Object draw distance' @('default','0.5','0.75','1.0','1.25','1.5') '1.0 avoids the aggressive pop-in of low settings.'
Field 'GraphicsFields' 'g' 'grass_lod' 'Grass distance' @('default','0.5','0.75','1.0') 'Reduce only if CPU-bound.'
Field 'GraphicsFields' 'g' 'texture_detail' 'Texture detail' @('default','full','-1','-2') 'Keep high detail unless memory is constrained.'
Field 'GraphicsFields' 'g' 'rt_local_shadows' 'RT local shadows' @('default','off','low','medium','high') 'An expensive setting in action scenes.'
Field 'GraphicsFields' 'g' 'rt_directional_shadows' 'RT sun shadows' @('default','off','low','medium','high') 'Native lighting setting.'
Field 'GraphicsFields' 'g' 'antilag2' 'AMD Anti-Lag 2' @('default','off','on') 'Off is the conservative frame-generation profile.'
Field 'GraphicsFields' 'g' 'reflection_quality' 'Reflection quality' @('default','low','medium','high','very high') 'Lower only if needed.'
Field 'InputFields' 'm' 'controls' 'Input mode' @('auto','pad','mnk') 'Pad = controller-only; mnk = mouse and keyboard. Steam Input can emulate an Xbox pad.'
Field 'InputFields' 'm' 'prompts' 'Button icons' @('auto','xbox','playstation','keys') 'Steam Input normally presents Xbox prompts.'
Field 'InputFields' 'm' 'ds_triggers' 'DualSense triggers' @('on','off') 'Native adaptive triggers where supported.'
Field 'InputFields' 'm' 'display_mode' 'Window mode' @('borderless','windowed') 'Native full-monitor borderless or normal window.'
Field 'InputFields' 'm' 'stream_budget' 'Native F10 memory budget' @('default','2000','3000','4000','5000','6000') 'Startup-only. Auto streaming honors a valid saved F10 budget.'
Field 'InputFields' 'm' 'perf_overlay' 'Startup performance panel' @('off','small','medium','large') 'Native panel. F3 alias or F9 toggles in-game.'
Field 'SystemFields' 'o' 'stream_budget' 'Streaming pool (MB)' @('auto','3600','2600','2000','6236','default') 'Auto = 3600 on RX 9070 XT unless F10 saved a pool. A numeric override fixes the startup budget; default delegates to the engine.'
Field 'SystemFields' 'o' 'shader_threads' 'Shader build threads' @('auto','fewer','few','max') 'Auto / fewer = 4; few = 2; max = logical CPU count.'
Field 'SystemFields' 'o' 'fg_guard' 'FSR artifact guards' @('on','off') 'On explicitly requests existing car, edge and HUD guards. Off leaves native defaults.'
Field 'SystemFields' 'o' 'window_helper' 'Window tools' @('on','off') 'F3 alias, Shift+2 screenshot and title branding.'
Field 'SystemFields' 'o' 'force_pad' 'Legacy controller override' @('off','on') 'Off keeps F10 input selection synchronized. On locks controller mode for troubleshooting.'
Field 'SystemFields' 'o' 'crash_diagnostics' 'AMD crash diagnostics' @('off','on') 'Optional DRED diagnostics; not a new driver fix.'
function File-For([string]$g){switch($g){'g'{$MafyGraphics};'m'{$MafyMenu};'o'{$MafyOptions}}}
function Refresh-Fields {
 $script:loading=$true
 try {
  if (-not $script:SelectedBuild -or -not $script:Compatible) {
   foreach($cb in $script:fields.Values){$cb.SelectedIndex=-1}
   $script:dirty=@{}; $script:baseline=@{}
   (UI 'GamePath').Text = if($script:SelectedBuild){$path=Get-MafyGameDir; if($path){$path}else{'No game folder selected'}}else{'Select a build first'}
   return
  }
  $files=@{g=(Get-MafyIni $MafyGraphics);m=(Get-MafyIni $MafyMenu);o=(Get-MafyOptions)}
  foreach($id in $script:fields.Keys){$parts=$id.Split('/');$cb=$script:fields[$id];$val=$files[$parts[0]][$parts[1]];if($null -eq $val -or $val -eq ''){$cb.SelectedIndex=-1}else{if(-not $cb.Items.Contains([string]$val)){[void]$cb.Items.Add([string]$val)};$cb.SelectedItem=[string]$val}}
  $script:dirty=@{}; $script:baseline=@{}; foreach($g in 'g','m','o'){$f=File-For $g;$script:baseline[$g]=if(Test-Path -LiteralPath $f){[IO.File]::ReadAllText($f)}else{''}}; $path=Get-MafyGameDir; if($path){(UI 'GamePath').Text=$path}else{(UI 'GamePath').Text='No game folder selected'}
 } finally {$script:loading=$false}
}
function Set-Field([string]$id,[string]$v){$cb=$script:fields[$id];if(-not $cb.Items.Contains($v)){[void]$cb.Items.Add($v)};$cb.SelectedItem=$v}
function Apply-Fields {
 if(-not $script:Compatible){throw 'This build uses its own settings. Use F10 or the Advanced editor.'}
 if((Test-MafyRunning) -or $script:running){throw 'Close the game before editing settings.'}
 if($script:editorDirty){throw 'Apply or discard the Advanced editor before saving other settings.'}
 foreach($group in 'g','m','o'){$f=File-For $group;$now=if(Test-Path -LiteralPath $f){[IO.File]::ReadAllText($f)}else{''};if($now -cne $script:baseline[$group]){throw 'Native settings changed on disk. Reload from F10 before applying.'}}
 foreach($group in 'g','m','o'){$delta=@{};foreach($id in $script:dirty.Keys){$parts=$id.Split('/');if($parts[0] -eq $group){$delta[$parts[1]]=$script:dirty[$id]}};Set-MafyIni (File-For $group) $delta}
 Refresh-Fields; Say 'Saved to shared settings'
}
function Select-Page([string]$page){foreach($p in 'Home','Graphics','Input','System','Advanced'){(UI "${p}Page").Visibility=if($p -eq $page){'Visible'}else{'Collapsed'}};(UI 'PageTitle').Text=if($page -eq 'Home'){'Play'}else{$page}}
function Set-Busy([bool]$busy) {
 $script:running=$busy
 $has=($null -ne $script:SelectedBuild)
 $edit=$has -and $script:Compatible -and -not $busy
 foreach($n in 'PlayHero','PlayFooter','BrowseGame','Refresh','ApplyAdvanced','EditGraphics','EditMenu','EditControls','EditOptions'){(UI $n).IsEnabled=$has -and -not $busy}
 foreach($n in 'Apply','BalancedPreset','CleanPreset','RestoreDetail','OriginalProfile'){(UI $n).IsEnabled=$edit}
 foreach($n in 'NavGraphics','NavInput'){(UI $n).IsEnabled=$has -and $script:Compatible}
 foreach($n in 'NavAdvanced','NavSystem','OpenData','OpenLogs','OpenReadme','Benchmark'){(UI $n).IsEnabled=$has}
 foreach($n in 'VersionPicker','RescanVersions'){(UI $n).IsEnabled=-not $busy}
 foreach($cb in $script:fields.Values){$cb.IsEnabled=$edit};(UI 'AdvancedText').IsReadOnly=($busy -or -not $has)
}
function Reset-Editor {
 $script:editorLoaded=$false;$script:editorDirty=$false;$script:editorFile=$null;$script:editorOriginal=$null
 (UI 'AdvancedText').Text='';(UI 'EditorPath').Text='Select a file';(UI 'BenchmarkText').Text='Run the same route twice to compare performance.'
}
function Find-MafyBuilds {
 foreach($folder in @(Get-ChildItem -LiteralPath $script:VersionsRoot -Directory | Sort-Object Name -Descending)) {
   $base=$null
   foreach($candidate in @($folder.FullName,(Join-Path $folder.FullName 'Larp'))){
    if((Test-Path -LiteralPath (Join-Path $candidate 'bin\launch.ps1') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $candidate 'bin\larp.exe') -PathType Leaf)){$base=$candidate;break}
   }
   if($base){
     $number=[version]'0.0'; if($folder.Name -match '(?i)v?([0-9]+\.[0-9]+(?:\.[0-9]+){0,2})'){try{$number=[version]$Matches[1]}catch{}}
     [pscustomobject]@{Name=$folder.Name; Root=$base; Number=$number}
   }
 }
}
function Test-CompatibleBuild([string]$path) {
 $helper=Join-Path $path 'launcher\settings.ps1'
 if(-not (Test-Path -LiteralPath $helper -PathType Leaf)){return $false}
 # A future build can retain the known settings helper. Different schemas remain launchable without typed edits.
 $hash=(Get-FileHash -LiteralPath $helper -Algorithm SHA256).Hash
 if($hash -notin @($script:KnownSettingsHash,'955eddbd78ecc4d8625b1944d3139e40b1fad93c0299554ca9fe529721172c6c')){return $false}
 $launch=[IO.File]::ReadAllText((Join-Path $path 'bin\launch.ps1'))
 return ($launch -match 'Get-MafyOptions' -and $launch -match 'Initialize-MafySettings' -and $launch -match 'OriginalPerformance')
}
function Use-Version($build) {
 $script:SelectedBuild=$build; $script:Compatible=$false
 Set-MafyRoot $(if($build){$build.Root}else{''})
 Reset-Editor
 if($build){
   $script:Compatible=Test-CompatibleBuild $build.Root
   if($script:Compatible){try{Initialize-MafySettings; [void](Get-MafyOptions)}catch{$script:Compatible=$false}}
   (UI 'VersionDetails').Text=if($script:Compatible){'Full launcher settings + F10 sync | isolated build files'}else{'Compatibility mode | launch + native INI editor; graphics/input presets disabled'}
   [IO.File]::WriteAllText($script:SelectionFile,$build.Name,(New-Object Text.UTF8Encoding($false)))
 }else{(UI 'VersionDetails').Text='No complete builds found. Extract a release into Versions, then rescan.'}
 Refresh-Fields; Select-Page 'Home'; Set-Busy (Test-MafyRunning)
 Say $(if($build){'Selected: '+$build.Name}else{'Add a version to get started'})
}
function Rescan-Versions {
 if($script:running -or (Test-MafyRunning)){throw 'Close the game before switching versions.'}
 $previous=if($script:SelectedBuild){$script:SelectedBuild.Name}elseif(Test-Path -LiteralPath $script:SelectionFile){[IO.File]::ReadAllText($script:SelectionFile).Trim()}else{''}
 $builds=@(Find-MafyBuilds | Sort-Object -Property @{Expression='Number';Descending=$true},@{Expression='Name';Descending=$true})
 $script:VersionLoading=$true
 try{
   $picker=UI 'VersionPicker'; $picker.Items.Clear()
   foreach($build in $builds){[void]$picker.Items.Add($build)}
   $next=@($builds | Where-Object {$_.Name -eq $previous} | Select-Object -First 1)
   if(-not $next.Count -and $builds.Count){$next=@($builds[0])}
   if($next.Count){$picker.SelectedItem=$next[0];Use-Version $next[0]}else{$picker.SelectedIndex=-1;Use-Version $null}
 }finally{$script:VersionLoading=$false}
}
function Start-Mafy([bool]$original=$false){
 if(-not $script:SelectedBuild){throw 'Select a version first.'}
 if(-not ((Test-Path -LiteralPath (Join-Path $MafyRoot 'bin\launch.ps1') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $MafyRoot 'bin\larp.exe') -PathType Leaf))){throw 'Selected build is missing files. Restore it or rescan versions.'}
 if($original -and -not $script:Compatible){throw 'Original profile is not available for this build.'}
 if((Test-MafyRunning) -or $script:running){throw 'The game is already running.'}
 if($script:dirty.Count){Apply-Fields};if($script:editorDirty){throw 'Apply or discard the Advanced editor first.'}
 $dir=Get-MafyGameDir;if(-not $dir){throw 'Select your game folder first.'};Set-MafyGameDir $dir
 $ps=Join-Path $MafyRoot 'bin\launch.ps1';$args='-NoProfile -ExecutionPolicy Bypass -File "'+$ps+'"';if($original){$args+=' -OriginalPerformance'}
 $runLogs=Join-Path $MafyRoot 'logs';[void][IO.Directory]::CreateDirectory($runLogs)
 $script:launchProc=Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList $args -WorkingDirectory $MafyRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $runLogs 'manager-launch.log') -RedirectStandardError (Join-Path $runLogs 'manager-launch.err')
 Set-Busy $true;Say 'Game launching. F10 owns settings until exit.';$win.WindowState='Minimized'
}
function Open-Folder([string]$path){[void][IO.Directory]::CreateDirectory($path);Start-Process explorer.exe -ArgumentList ('"'+$path+'"')}
function Load-Editor([string]$path){
 if(-not $script:SelectedBuild -or $script:running -or (Test-MafyRunning)){return}
 if($script:editorDirty -and -not (Confirm 'Discard unsaved advanced edits?')){return}
 $script:editorLoaded=$false;$script:editorFile=$path;$text=if(Test-Path -LiteralPath $path){[IO.File]::ReadAllText($path)}else{''};$script:editorOriginal=$text;(UI 'AdvancedText').Text=$text;(UI 'EditorPath').Text=$path;$script:editorDirty=$false;$script:editorLoaded=$true
}
(UI 'AdvancedText').Add_TextChanged({if($script:editorLoaded){$script:editorDirty=((UI 'AdvancedText').Text -cne $script:editorOriginal)}})
(UI 'NavHome').Add_Click({Select-Page 'Home'})
(UI 'NavGraphics').Add_Click({Select-Page 'Graphics'})
(UI 'NavInput').Add_Click({Select-Page 'Input'})
(UI 'NavSystem').Add_Click({Select-Page 'System'})
(UI 'NavAdvanced').Add_Click({Select-Page 'Advanced'})
(UI 'PlayHero').Add_Click({Try-Ui {Start-Mafy}});(UI 'PlayFooter').Add_Click({Try-Ui {Start-Mafy}})
(UI 'OriginalProfile').Add_Click({Try-Ui {Start-Mafy $true}})
(UI 'Apply').Add_Click({Try-Ui {Apply-Fields}})
(UI 'Refresh').Add_Click({Try-Ui {if($script:dirty.Count -and -not (Confirm 'Discard unsaved changes and reload native settings?')){return};Refresh-Fields;Say 'Reloaded from F10 settings'}})
(UI 'BrowseGame').Add_Click({Try-Ui {$dlg=New-Object System.Windows.Forms.FolderBrowserDialog;$dlg.Description='Select the folder containing game_scarlett_master.exe or game.exe';$dlg.ShowNewFolderButton=$false;$d=Get-MafyGameDir;if($d -and (Test-Path -LiteralPath $d)){$dlg.SelectedPath=$d};if($dlg.ShowDialog() -eq 'OK'){Set-MafyGameDir $dlg.SelectedPath;(UI 'GamePath').Text=Get-MafyGameDir;Say 'Game folder saved'};$dlg.Dispose()}})
(UI 'OpenData').Add_Click({Try-Ui {Open-Folder $MafyData}});(UI 'OpenLogs').Add_Click({Try-Ui {Open-Folder (Join-Path $MafyRoot 'logs')}})
(UI 'OpenLauncher').Add_Click({Try-Ui {Open-Folder $PSScriptRoot}});(UI 'OpenReadme').Add_Click({Try-Ui {Start-Process notepad.exe -ArgumentList ('"'+(Join-Path $MafyRoot 'README.txt')+'"')}})
(UI 'SteamHelp').Add_Click({Start-Process 'https://help.steampowered.com/en/faqs/view/6A0E-6C3B-4CC0-7DB2'});(UI 'ControllerTest').Add_Click({Start-Process control.exe -ArgumentList 'joy.cpl'})
(UI 'BalancedPreset').Add_Click({Set-Field 'g/resolution' '2560x1440';Set-Field 'g/upscaler' 'fsr';Set-Field 'g/upscaler_mode' 'quality';Set-Field 'g/lod_scale' '1.0';Set-Field 'g/frame_rate' '60';Set-Field 'o/stream_budget' 'auto';Set-Field 'o/shader_threads' 'fewer';Say 'Smooth preset staged. Apply to save.'})
(UI 'CleanPreset').Add_Click({Set-Field 'g/upscaler' 'fsr';Set-Field 'g/upscaler_mode' 'quality';Set-Field 'g/frame_generation' 'off';Set-Field 'o/fg_guard' 'on';Say 'Clean image preset staged; disables generated-frame artifacts by disabling FG.'})
(UI 'RestoreDetail').Add_Click({Set-Field 'g/lod_scale' '1.0';Say 'Draw distance staged.'})
(UI 'MakeShortcut').Add_Click({Try-Ui {$shell=New-Object -ComObject WScript.Shell;$desktop=[Environment]::GetFolderPath('Desktop');$sc=$shell.CreateShortcut((Join-Path $desktop 'Larping Mafy.lnk'));$sc.TargetPath=Join-Path $script:ManagerRoot 'Larping Mafy Launcher.exe';$sc.WorkingDirectory=$script:ManagerRoot;$sc.IconLocation=(Join-Path $PSScriptRoot 'assets\monkey.ico')+',0';$sc.Save();Say 'Desktop shortcut created'}})
(UI 'EditOptions').Add_Click({Load-Editor $MafyOptions})
(UI 'EditGraphics').Add_Click({Load-Editor $MafyGraphics});(UI 'EditMenu').Add_Click({Load-Editor $MafyMenu});(UI 'EditControls').Add_Click({Load-Editor (Join-Path $MafyRoot 'controls.ini')})
(UI 'ApplyAdvanced').Add_Click({Try-Ui {if(-not $script:editorFile){throw 'Choose an INI first.'};if((Test-MafyRunning) -or $script:running){throw 'Close the game first.'};if($script:dirty.Count){throw 'Apply or reload the regular fields first.'};$current=if(Test-Path -LiteralPath $script:editorFile){[IO.File]::ReadAllText($script:editorFile)}else{''};if($current -cne $script:editorOriginal){throw 'The file changed on disk. Reload it first.'};$new=(UI 'AdvancedText').Text;Write-MafyText $script:editorFile $new;$script:editorOriginal=$new;$script:editorDirty=$false;Refresh-Fields;Say 'Advanced settings saved'}})
(UI 'Benchmark').Add_Click({Try-Ui {$log=Join-Path $MafyRoot 'logs\play.log';if(-not (Test-Path -LiteralPath $log)){throw 'No completed play.log found.'};$fps=@();foreach($line in Get-Content -LiteralPath $log){if($line -match 'host: ([\d.]+) fps, .*?, (\d+) draws/frame' -and [int]$Matches[2] -ge 1500){$fps += [double]::Parse($Matches[1],[Globalization.CultureInfo]::InvariantCulture)}};if($fps.Count -lt 8){(UI 'BenchmarkText').Text='Not enough compatible in-world samples. Play a repeatable route and close the game.';return};$stats=$fps|Measure-Object -Average -Minimum -Maximum;(UI 'BenchmarkText').Text=('Completed-run host samples: {0}; mean {1:N1} FPS; min/max {2:N1} / {3:N1}. These are sampled host FPS, not 1% lows or generated FPS.' -f $fps.Count,$stats.Average,$stats.Minimum,$stats.Maximum)}})
$timer=New-Object Windows.Threading.DispatcherTimer;$timer.Interval=[TimeSpan]::FromSeconds(1)
$timer.Add_Tick({try{$alive=(Test-MafyRunning) -or ($null -ne $script:launchProc -and -not $script:launchProc.HasExited);if($alive -and -not $script:running){Set-Busy $true;Say 'Game running; native settings owned by F10.'};if(-not $alive -and $script:running){Set-Busy $false;$exitCode=if($null -ne $script:launchProc){$script:launchProc.ExitCode}else{0};$script:launchProc=$null;$script:editorLoaded=$false;$script:editorDirty=$false;$script:editorFile=$null;(UI 'AdvancedText').Text='';(UI 'EditorPath').Text='Select a file';Refresh-Fields;$win.WindowState='Normal';if($exitCode -eq 0){Say 'Game closed; F10 changes reloaded.'}else{Say "Game exited ($exitCode); see logs\manager-launch.err or play.log. Settings reloaded."}}}catch{Say $_.Exception.Message}})
$win.Add_Closing({param($sender,$e) if($script:running -or (Test-MafyRunning)){$e.Cancel=$true;Say 'Close the game first to keep its launcher and Steam Input session alive.';return};if(($script:dirty.Count -or $script:editorDirty) -and -not (Confirm 'Close without saving pending launcher edits?')){$e.Cancel=$true}else{$timer.Stop()}})
(UI 'VersionPicker').Add_SelectionChanged({
 if($script:VersionLoading){return}
 $picker=UI 'VersionPicker';$new=$picker.SelectedItem
 if(-not $new){return}
 if($script:SelectedBuild -and $new.Root -eq $script:SelectedBuild.Root){return}
 if($script:running -or (Test-MafyRunning) -or (($script:dirty.Count -or $script:editorDirty) -and -not (Confirm 'Discard unsaved edits and switch builds?'))){
   $script:VersionLoading=$true;try{$picker.SelectedItem=$script:SelectedBuild}finally{$script:VersionLoading=$false};return
 }
 Try-Ui {Use-Version $new}
})
(UI 'RescanVersions').Add_Click({Try-Ui {if(($script:dirty.Count -or $script:editorDirty) -and -not (Confirm 'Discard unsaved edits and rescan builds?')){return};Rescan-Versions}})
(UI 'OpenVersions').Add_Click({Try-Ui {Open-Folder $script:VersionsRoot}})
if(Test-MafyRunning){Set-Busy $true;Say 'Game is already running. Close it, then rescan versions.'}else{Try-Ui {Rescan-Versions}}
$timer.Start();[void]$win.ShowDialog()
