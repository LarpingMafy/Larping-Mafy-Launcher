LARPING MAFY v1.1.1 - RX 9070 XT Optimized
========================================
Single-player Windows AMD edition. Based on your supplied v1.0.1 package,
LARP v1.2.3-amd-full, commit c6ffd7b. No game files included.

INSTALL
1. Extract into a NEW folder. Do not overwrite your working installation.
2. Copy your old cache, data, game-dir.txt, and controls.ini (if present) into the new Larp folder.
   Do not copy the old bin, options.ini or launcher folder over this release.
3. Run Larping Mafy Launcher.exe. If needed, use Larping Mafy.cmd for visible diagnostic output.
4. Choose the folder containing game_scarlett_master.exe or game.exe. Press Play.
   Series X is the GUI default. series-s.cmd remains available.
5. F10 edits native game settings. Close the game to refresh the launcher. Settings are never
   automatically saved on launcher close. Apply changes explicitly; Play applies pending fields.

HARDWARE PROFILE
RX 9070 XT / 16 GB VRAM, Ryzen 5 9600X / 6c12t, 32 GB DDR5, 1440p.
Fixed startup streaming pool: 3600 MB on Auto (unless a valid native F10 budget was saved).
Select 6236 for the prior pool, or default to defer to the game. Compare before committing.
Object draw distance 1.0 default, FSR Quality default, native settings preserved when present.
Original shader wait 4 ms and 2500 ms grace, 4 preload threads, 3 DirectStorage workers,
8192 hot pipelines, native direct memory feed retained. Shader threads: Auto/Fewer 4,
Few 2, Max logical processor count. These are configuration changes, not engine rewrites.
AL2+FG remains off on the smooth profile. Native anti-lag selection is exposed in graphics.
Existing FSR car/edge/shadow/HUD artifact safeguards explicitly enabled; no new FSR algorithm.
Clean image profile disables FG, which avoids generated-frame artifacts but lowers displayed FPS.
A smaller streaming pool can lower memory pressure but can also reduce texture residency.

WINDOW / INPUT / HUD
Native display mode choices in this binary are borderless and windowed. Borderless fills the
monitor without forcing Windows taskbar visibility or changing desktop cursors. Exclusive
fullscreen and exact pixel coverage are not guaranteed. Gamepad mode is default; native F10
controls selection is authoritative. Legacy force-pad override is optional, restart-only.
The original executable is unchanged, so any native cursor bug can remain; no global cursor hack.
Steam Controller: add Larping Mafy Launcher.exe as a non-Steam title, enable Steam Input, select Gamepad
(Xbox-compatible) template, launch from Steam. Compatibility depends on Steam's emulation and
whether the runtime detects it. Windows joy.cpl test available. No SteamOS/Linux build included.
F3 aliases native F9 while the game is foreground. F9 remains a fallback. The existing native
panel cycle, size, background and metrics are unchanged, not a new custom overlay. F3 forwarding
may not work if the runtime uses raw input only. Shift+2 copies the visible client area if desktop
capture is supported; exclusive/HDR capture may differ. Window helper is optional.

PERFORMANCE / TESTING
Analyze last run reads sampled in-world host FPS from play.log, not generated FPS or 1% lows.
No automatic gameplay benchmark or simulated controls imported from Jaxe. Use the same route,
same save, cache, F10 settings, then compare Auto and 6236. No runtime tests on Windows were
possible. Shader binaries/cache ABI are unchanged; keep your existing compatible cache.
DRED is diagnostics, not the Jaxe AMD device-removed fix. No NVIDIA RC or co-op code included.
No async-queue/buffer-view engine patches, HDR overlay fix, or new HUD size/cycle engine code.
Those require compatible engine source and testing. FSR ghosting may remain.

UPDATING / SOURCE
The launcher is separated under launcher/ (Main.xaml, Launcher.ps1, settings.ps1, WindowTools.cs,
assets, bootstrap.c). Replace those files and Larping Mafy Launcher.exe for a compatible launcher update;
see launcher/INTEGRATION.txt for adapting a future engine build. No updater downloads executables.
Backups of the v1.0.1 launch script and earlier script are retained in bin. See BUILD.txt for original
engine attribution and checksum. The original LARP upstream is GPL-3.0-or-later; launcher additions
are provided as source with this package. Third-party binaries retain their original terms.
Support / source of original engine: https://github.com/SousaTrashBin/larp/tree/v1.2.3-amd-full
