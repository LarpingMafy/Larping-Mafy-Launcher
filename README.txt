LARPING MAFY - VERSION MANAGER (1.1.1)

1. Extract this archive into a new permanent folder. Start Larping Mafy Launcher.exe (or the .cmd for diagnostics).
2. Put each complete extracted release into Versions/<unique version name>/. Both flat packages and packages with a Larp subfolder are recognized. Example:
   Versions/Larping Mafy v1.0.1 - RX 9070 XT Optimized/Larp/bin/larp.exe
   Versions/Larping Mafy v1.1 - RX 9070 XT Optimized/Larp/bin/larp.exe
3. Use Rescan, select a release and choose its game installation folder. Press Play. Last selected release is remembered in selected-version.txt. The manager does not auto-download or update builds.
4. Copy the complete existing build directories if you want to preserve their saves, cache, settings and game-dir.txt. Do not move only the executable. Settings, saves, shader caches and logs remain separate per version. If you want to migrate saves, back them up and copy them manually only after confirming compatibility. No automatic save sync or shader cache sharing.
5. The supplied v1.1 release uses full typed settings and F10 reload. A release with an unknown settings helper is still playable and exposes the raw native INI editor; typed presets are disabled to avoid incompatible settings writes. F10 remains available in game. Each release has its own game folder setting. Old builds can retain their own limitations or bugs.
6. The manager starts the selected release's bin/launch.ps1 with its own working directory. Switching and edits are blocked while a game is running. It never replaces a build's engine files. Keep the manager's launcher/ folder separate from any release's launcher/ folder. The latter may be required by that release.
7. For future launcher updates replace only the root launcher/ folder and root Larping Mafy Launcher.exe/.cmd. Preserve Versions/ and selected-version.txt. The included PowerShell, XAML and C bootstrap source are editable. A compatible new build may retain the v1.1 settings helper; otherwise the manager uses compatibility mode. Do not copy the manager settings.ps1 into a release.
8. For Steam Input, add the root manager exe to Steam, enable Steam Input and use the Gamepad template. Controller compatibility is dependent on the selected release.
9. If a launch fails inspect that release's logs/manager-launch.err, manager-launch.log and play.log. Windows runtime testing is still needed. This manager adds no renderer, DLL, shader or engine changes.

Brand refresh: closed-mouth mascot in UI, shortcut and embedded EXE icon. Milkyway DEMO by RagamKata Studio is rendered as personal-use title artwork; no font installation or font file included. Standard Windows title bar remains system-rendered. For commercial use, license the font.
Compatible with known v1.1 and v1.1.1 settings helpers. True uncapped FPS is not supported by the existing AMD engine; no artificial 1000 FPS preset has been added. Existing custom settings are preserved.
