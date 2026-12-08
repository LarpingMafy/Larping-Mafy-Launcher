# Larping Mafy v1.1.1 — RX 9070 XT Optimized

**An AMD-focused LARP build designed for smoother gameplay, improved frame pacing, and a more accessible user experience.**

Larping Mafy is a single-player project based on the LARP v1.2.3 AMD fork, featuring selected improvements inspired by Jaxe while preserving the original AMD rendering engine and shader compatibility.

The project prioritizes stability, reduced stuttering during intensive gameplay, and ease of use through a custom standalone launcher.

## 🚀 Performance & Optimization

- Specifically tuned for the AMD Radeon RX 9070 XT, Ryzen 5 9600X and 32 GB DDR5 RAM.
- Optimized shader compilation scheduling.
- Fixed streaming memory budget designed for 16 GB VRAM GPUs.
- Reduced pipeline compilation waits during gameplay.
- AMD-specific memory management optimizations.
- FSR upscaling and frame generation support.
- Existing FSR ghosting and disocclusion mitigations enabled.
- Reversible performance profiles for benchmarking.
- Original AMD rendering engine and shader compatibility preserved.

## 🐒 Custom Launcher

Larping Mafy introduces its own standalone launcher featuring a custom tropical-inspired interface.

- Integrated version manager.
- Automatic detection of builds inside the `Versions` folder.
- Independent configuration and cache management for each version.
- Graphics, rendering and input settings.
- Shared configuration with the in-game F10 menu.
- Game installation folder selection.
- Configurable shader compilation threads.
- Performance log analysis.
- Custom mascot, application icon and Milkyway typography.
- Editable launcher source code for future development.

## 🎮 Quality of Life

- Controller-only and keyboard/mouse input modes.
- Steam Input compatibility through gamepad emulation.
- Native fullscreen borderless support.
- Game-window-level cursor handling.
- F3 performance overlay shortcut.
- Shift+2 screenshot shortcut.
- Adjustable upscaling quality.
- No multiplayer components.

## 📦 Installation

1. Download and extract the latest full release.
2. Open `Larping Mafy Launcher.exe`.
3. Select your game installation directory.
4. Select your preferred build.
5. Adjust your graphics and input settings.
6. Press **Play**.

Future versions can be installed by extracting them into the launcher's `Versions` directory.

## 🖥️ Target Configuration

| Component | Hardware |
|---|---|
| GPU | AMD Radeon RX 9070 XT — 16 GB |
| CPU | AMD Ryzen 5 9600X |
| RAM | 32 GB DDR5 (but surely works on 16gb, ram IG is only around 9,5 to 10GB) |
| Resolution | 2560 × 1440 |
| OS | Windows 11 |
| Graphics API | DirectX 12 |

Other compatible AMD configurations may work but have not been extensively tested.

## ⚠️ Known Limitations

- Occasional FSR frame generation ghosting may still occur.
- Steam Controller compatibility depends on Steam Input emulation.
- True uncapped framerate requires further engine development.
- AMD driver-related device removal crashes may still occur.
- Performance improvements may vary depending on hardware, drivers and shader cache state.

## 🛠️ Development

The launcher is developed using PowerShell, WPF/XAML, C# and a native C bootstrap executable.

The project separates launcher development from engine development, allowing interface updates and new builds to be distributed independently.

## Credits

- **LarpCity** — Original LARP project.
- **SousaTrashBin** — AMD engine fork and AMD-specific improvements.
- **Jaxe / Eikkapine** — Inspiration for performance tuning and quality-of-life improvements.
- **AMD** — FidelityFX Super Resolution and frame generation technologies.

Larping Mafy is an independent community project and is not affiliated with Rockstar Games, Take-Two Interactive or AMD.

Game files are not included. Users must provide their own legitimately acquired game files.

**Stability first. Performance second. Monkey always.**
