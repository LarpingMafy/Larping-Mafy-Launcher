LARPING MAFY v1.1.1 — AVAILABLE SOURCE PACKAGE

This is a source-only extraction of Larping-Mafy-v1.1.1-Full-New-Launcher.zip,
with the latest closed-mouth monkey and rendered Milkyway title artwork.
It preserves the original directory layout so you can overlay editable files on a backup
of your full installation. It is not a standalone playable build.

ROOT launcher/ — the standalone version manager.
Versions/.../Larp/launcher/ — the individual v1.1.1 launcher (not interchangeable).
Versions/.../Larp/bin/launch.ps1 — AMD profile and engine startup.
Versions/.../Larp/bin/prewarm.ps1 — shader prewarm startup.
Versions/.../Larp/bin/configure.ps1 — game directory configuration.
Both launcher folders contain Launcher.ps1 (logic), Main.xaml (UI), settings.ps1
(INI access), WindowTools.cs (native window helper), bootstrap.c (native executable
entry point), and assets/. The original backup scripts and settings examples are included.
Shader replacement .interface and .views metadata are retained, but they are not shader source.

EDIT / RUN
Extract this archive over a COPY of the matching full build if you want to test the scripts.
Use Larping Mafy.cmd for a console with diagnostics. Editing the XAML, PowerShell,
C# helper or PNG artwork generally does not require recompiling the bootstrap.
To rebuild its embedded EXE icon, replace assets/monkey.ico, then open an x64 Native
Tools Command Prompt for Visual Studio with C++ and Windows SDK installed, and run
launcher\build-bootstrap.cmd. Do this separately in each launcher folder if needed.
The resource and build scripts are newly supplied equivalents, not recovered original
compiler invocations. They have not been executed with MSVC in this environment.
The two generated launcher binaries need not be byte-for-byte identical to earlier EXEs.

ENGINE SOURCE — separate upstream repository
The supplied engine is LARP AMD v1.2.3-amd-full. BUILD.txt identifies commit c6ffd7b.
Verified SHA-256 of bundled bin/larp.exe:
02c6acfdebe3ee5e4f344732a3f4ddd12d2b9b307bbaedcd2a7fc47a801a8956
This equals the manifest hash. The launcher changes do not constitute a source-level engine fork.
Repository: https://github.com/SousaTrashBin/larp
Commit: https://github.com/SousaTrashBin/larp/commit/c6ffd7b
Checkout (with Git and network access):
  git clone https://github.com/SousaTrashBin/larp.git
  cd larp
  git checkout --detach c6ffd7b
  git submodule update --init --recursive
Follow the upstream build documentation and license. No engine build has been performed here.
The GitHub commit was verified, but downloading its complete source was blocked by network/DNS access.
The source of third-party DLLs, compiled shader replacements and legacy launcher is not in the supplied
archive. No decompiled code is represented as source. See EXCLUDED-BINARIES.txt for omitted entries.
The original game itself is separate and not supplied. No font files are redistributed;
the rendered Milkyway title artwork from the full package is included.
