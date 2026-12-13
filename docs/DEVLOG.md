# Orion Shell Development Log

Reverse-chronological record of completed tasks in `~/orion-shell` (fork of `caelestia-dots/shell` v2.5.0, GPL-3.0). Entries and commit links are permanent (`docs/ai-trace.md`).

## [T-060] 2026-12-13 — Independent System Audio & Microphone Toggles for Screen Recorder (`orion`)
- **Requested task:** Let users independently toggle system audio and microphone on or off when recording fullscreen or a region from `Super + U`.
- **Solution summary:**
  - Created `tools/orion-record.sh` (`--start [--region] [--system-audio] [--mic]`, `--pause`, `--stop`) launching `gpu-screen-recorder` completely detached with `/dev/null` stdio, mixing both streams into a single Opus track (`-a "default_output|default_input"`) when both are enabled, cleanly finalizing via `SIGINT`, and saving to `~/Videos/Recordings/`.
  - Added persisted `recordSystemAudio` (default `true`) and `recordMic` (default `false`) toggles in `services/Recorder.qml` and switched start/pause/stop to `tools/orion-record.sh`.
  - Simplified `SplitButton` in `modules/utilities/cards/Record.qml` to `Fullscreen` / `Region` and added two tonal `IconTextButton` toggles (`System audio` and `Microphone`) directly below the header when idle.
- **Files touched:** `tools/orion-record.sh`, `services/Recorder.qml`, `modules/utilities/cards/Record.qml`, `docs/plans/082-recorder-system-audio-and-mic-toggles.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/082-recorder-system-audio-and-mic-toggles.md` | `docs/ai-trace.md#t-060` | Commits: `7de83d2e`
- **Verification:** `./tools/check-gates.sh` (pass: 62 QML, 6 bash, 2 Lua), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors), `ffprobe` verified `h264` + mixed `opus` stream.
- **Next step:** User tests recording with System audio, Microphone, both, or neither from `Super + U`.

## [T-059] 2026-12-13 — Fix Screen Recorder Dying After 3 Seconds Due to SIGPIPE (`orion`)
- **Requested task:** Fix screen recording from `Super + U` (`Record.qml`) cancelling itself after ~3 seconds even with `intel-media-driver` installed.
- **Solution summary:**
  - Updated `services/Recorder.qml` to launch `caelestia record` with `</dev/null >/dev/null 2>&1` so `gpu-screen-recorder` no longer inherits `Quickshell.Io.Process`'s stdout/stderr pipe (which closed after 1 s and killed `gpu-screen-recorder` with `SIGPIPE` when it printed its 3-second `update fps` status line).
  - Detached `pause` and `stop` via `Quickshell.execDetached` with `/dev/null` redirection so `stop`'s notification action wait never blocks `commandProc`.
- **Files touched:** `services/Recorder.qml`, `docs/plans/081-fix-recorder-sigpipe.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/081-fix-recorder-sigpipe.md` | `docs/ai-trace.md#t-059` | Commits: `ca7c938f`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests a 5-second recording from `Super + U`, pauses/stops it, and verifies the saved `.mp4` in `~/Videos/Recordings/`.

## [T-058] 2026-12-13 — Auto-Detect GPU Vendor for VA-API Screen Recording Drivers in `install.sh` (`orion`)
- **Requested task:** Add VA-API hardware video encoding driver installation to `install.sh` for `gpu-screen-recorder`, detecting GPU vendor dynamically so non-Intel systems don't install Intel drivers.
- **Solution summary:**
  - Added `detect_gpu_video_packages()` in `install.sh` inspecting `/sys/class/drm/card*/device/vendor` (Intel `0x8086` -> `intel-media-driver`, AMD `0x1002` -> `mesa`, NVIDIA/VM -> no extra package) and wired detected packages into `install_deps()`.
- **Files touched:** `install.sh`, `docs/plans/080-install-gpu-vaapi-autodetect.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/080-install-gpu-vaapi-autodetect.md` | `docs/ai-trace.md#t-058` | Commits: `2c283b84`
- **Verification:** `./tools/check-gates.sh` (pass, `bash -n`), live function test on this MSI hybrid Intel+NVIDIA laptop outputs `intel-media-driver`.
- **Next step:** User can run `sudo pacman -S intel-media-driver` (or `./install.sh --update --skip-build`) to enable hardware screen recording on this laptop.

## [T-057] 2026-12-13 — Remove All Wheel/Scroll Handling from Nexus `SliderRow` (`orion`)
- **Requested task:** Revert horizontal scroll handling on Nexus sliders so neither vertical nor horizontal scroll adjusts sliders (click/drag only).
- **Solution summary:**
  - Cleanly reverted `5b6f8004` via `git revert` (`be44d37d`), leaving `modules/nexus/common/SliderRow.qml` completely free of wheel handlers.
- **Files touched:** `modules/nexus/common/SliderRow.qml`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-057` | Commits: `be44d37d` (reverts `5b6f8004`)
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** Ready to push to GitHub when user confirms.

## [T-056] 2026-12-13 — Horizontal-Only Scroll Adjustment on Nexus `SliderRow` (`orion`)
- **Requested task:** Allow adjusting Nexus sliders with horizontal scroll (touchpad 2-finger horizontal swipe / horizontal wheel) while keeping vertical scroll dedicated strictly to page scrolling.
- **Solution summary:**
  - Added a `WheelHandler` inside `StyledSlider` in `modules/nexus/common/SliderRow.qml` that explicitly rejects vertical-dominant wheel events (`event.accepted = false`) and applies proportional horizontal deltas (`(dx / 120) * GlobalConfig.services.audioIncrement`) clamped to `[0, 1]`.
- **Files touched:** `modules/nexus/common/SliderRow.qml`, `docs/plans/079-horizontal-scroll-on-nexus-sliders.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/079-horizontal-scroll-on-nexus-sliders.md` | `docs/ai-trace.md#t-056` | Commits: `5b6f8004`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests vertical vs horizontal scrolling over sliders in Nexus.

## [T-055] 2026-12-13 — Disable Wheel Capture on Nexus `SliderRow` (`orion`)
- **Requested task:** Prevent mouse wheel / touchpad scrolling from accidentally modifying sliders while scrolling down Nexus settings pages.
- **Solution summary:**
  - Removed the `CustomMouseArea` wheel wrapper from `modules/nexus/common/SliderRow.qml` and placed `StyledSlider` directly in the `ColumnLayout`, so drag/click still adjusts sliders while scroll events pass cleanly to the page scroll view.
- **Files touched:** `modules/nexus/common/SliderRow.qml`, `docs/plans/078-disable-slider-wheel-in-nexus.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/078-disable-slider-wheel-in-nexus.md` | `docs/ai-trace.md#t-055` | Commits: `9bcb9e01`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User verifies smooth page scrolling over sliders in Nexus.

## [T-054] 2026-12-13 — Organize Nexus Wallpaper & Style Page Into Clear Sections (`orion`)
- **Requested task:** Reorganize the flat, cluttered `Wallpaper & style` page in Nexus into clear, intuitive sections for new users.
- **Solution summary:**
  - Grouped `modules/nexus/pages/WallpaperAndStyle.qml` into 4 cleanly separated `SectionHeader` card groups (`Wallpaper`, `ASCII art`, `Appearance & glass`, `Window layout`) with dynamic `first`/`last` rounded caps and conditional hiding of the `ASCII art` header when wallpapers are disabled.
- **Files touched:** `modules/nexus/pages/WallpaperAndStyle.qml`, `docs/plans/077-organize-nexus-wallpaper-style-page.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/077-organize-nexus-wallpaper-style-page.md` | `docs/ai-trace.md#t-054` | Commits: `f78d42ef`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User reviews the reorganized `Wallpaper & style` page in Nexus.

## [T-053] 2026-12-13 — ASCII Detail Level Slider (4 Levels) & Color/Monochrome Toggle in Nexus (`orion`)
- **Requested task:** Expose controls in Nexus to raise/lower ASCII wallpaper detail and switch between TrueColor and Monochrome accent mode.
- **Solution summary:**
  - Extended `tools/ascii-wallpaper.py` to support 4 detail densities (`low`, `medium`, `high`, `ultra` down to `4x7` cells) and replaced `.getdata()` with `get_flattened_data()` fallback to remove Pillow 14 deprecation warnings.
  - Updated `services/OrionConfig.qml` to validate and persist all 4 detail levels.
  - Added `ASCII detail` (`SliderRow`: Low / Medium / High / Ultra) and `ASCII color` (`ToggleRow`: TrueColor vs Monochrome theme accent) in `modules/nexus/pages/WallpaperAndStyle.qml` (visible when ASCII mode is active).
- **Files touched:** `tools/ascii-wallpaper.py`, `services/OrionConfig.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `docs/plans/076-ascii-detail-and-color-controls.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/076-ascii-detail-and-color-controls.md` | `docs/ai-trace.md#t-053` | Commits: `ab15425f`
- **Verification:** `python3 tools/ascii-wallpaper.py --density ultra --color mono` (pass, 0 warnings), `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests the `ASCII detail` slider and `ASCII color` toggle in Nexus and confirms if ready to push to GitHub.

## [T-052] 2026-12-13 — Top-Left to Bottom-Right Liquid Ripple & Nexus Transition Speed Slider (`orion`)
- **Requested task:** Anchor the liquid holographic wallpaper ripple to expand from top-left to bottom-right, make it slower by default, and expose a configurable speed slider in Nexus.
- **Solution summary:**
  - Updated `assets/shaders/wallpaper_dissolve.frag` (and recompiled `assets/shaders/wallpaper_dissolve.frag.qsb` atomically) to expand diagonally from `(0, 0)` (top-left) to `(1, 1)` (bottom-right) with aspect-normalized distance (`length(delta) / 2.04`) and organic FBM fluid warp.
  - Persisted `wallpaperTransitionMs` (default `2400 ms`, clamped `400..4400 ms`) in `services/OrionConfig.qml`, wired `modules/background/Wallpaper.qml` to `OrionConfig.wallpaperTransitionMs` (`Easing.InOutSine`, cleanup `+100 ms`), and added the `Wallpaper transition` `SliderRow` (`0.4s` – `4.4s`) in `modules/nexus/pages/WallpaperAndStyle.qml`.
- **Files touched:** `assets/shaders/wallpaper_dissolve.frag`, `assets/shaders/wallpaper_dissolve.frag.qsb`, `services/OrionConfig.qml`, `modules/background/Wallpaper.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `docs/plans/075-diagonal-ripple-and-transition-slider.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/075-diagonal-ripple-and-transition-slider.md` | `docs/ai-trace.md#t-052` | Commits: `1e5f2b00`, `ba2ea21e`
- **Verification:** `/usr/lib/qt6/bin/qsb` compile OK, `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests the top-left to bottom-right wave and adjusts speed in Nexus (`Wallpaper & style -> Wallpaper transition`).

## [T-051] 2026-12-13 — Slow Liquid Holographic Ripple Transition to 1750 ms (`orion`)
- **Requested task:** Slow down the liquid holographic wallpaper ripple transition slightly for a more cinematic feel.
- **Solution summary:**
  - Updated `anim.duration` to `1750 ms` and cleanup `Timer.interval` to `1820 ms` in `modules/background/Wallpaper.qml`.
- **Files touched:** `modules/background/Wallpaper.qml`, `docs/plans/074-slower-liquid-ripple-duration.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/074-slower-liquid-ripple-duration.md` | `docs/ai-trace.md#t-051` | Commits: `ced92312`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User validates the 1750 ms pacing and decides whether to push the new commits.

## [T-050] 2026-12-13 — Ultra-Fluid Liquid-Glass / Holographic Ripple Wallpaper Shader (`orion`)
- **Requested task:** Make the wallpaper transition feel genuinely fluid and stylish rather than quantized/steppy.
- **Solution summary:**
  - Replaced the cell-grid shader in `assets/shaders/wallpaper_dissolve.frag` (and recompiled `assets/shaders/wallpaper_dissolve.frag.qsb` atomically) with a continuous 3-octave FBM liquid-ink ripple expansion featuring subtle refractive water-glass displacement, delicate chromatic sheen along the wavefront, and a soft Orion accent rim glow.
  - Updated `modules/background/Wallpaper.qml` to `1150 ms` `Easing.OutCubic` (cleanup timer `1220 ms`).
- **Files touched:** `assets/shaders/wallpaper_dissolve.frag`, `assets/shaders/wallpaper_dissolve.frag.qsb`, `modules/background/Wallpaper.qml`, `docs/plans/073-liquid-holographic-ripple-shader.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/073-liquid-holographic-ripple-shader.md` | `docs/ai-trace.md#t-050` | Commits: `f8090aad`, `499c6e86`
- **Verification:** `/usr/lib/qt6/bin/qsb` compile OK, `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests the liquid holographic ripple transition with `>ascii` and wallpaper switches.

## [T-049] 2026-12-13 — Smooth Monospace-Proportioned "ASCII Painting" Shader Transition (`orion`)
- **Requested task:** Make the GPU wallpaper transition smoother and feel like ASCII characters being painted across the desktop rather than abrupt flashing mosaic blocks.
- **Solution summary:**
  - Refined `assets/shaders/wallpaper_dissolve.frag` (and recompiled `assets/shaders/wallpaper_dissolve.frag.qsb` atomically) to use a fine `160x54` monospace-proportioned character grid, full-screen `[0.0, 0.78]` diagonal + organic radial propagation wave, crisp real-texture sampling with top-to-bottom per-character `glyphFill`, smooth `smoothstep` alpha fade, and a gentle phosphor bell-curve accent highlight (`0.30`).
  - Updated `modules/background/Wallpaper.qml` to `1350 ms` `Easing.InOutSine` (cleanup timer `1420 ms`).
- **Files touched:** `assets/shaders/wallpaper_dissolve.frag`, `assets/shaders/wallpaper_dissolve.frag.qsb`, `modules/background/Wallpaper.qml`, `docs/plans/072-smooth-ascii-paint-shader.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/072-smooth-ascii-paint-shader.md` | `docs/ai-trace.md#t-049` | Commits: `bb41805e`, `ef58ba0e`
- **Verification:** `/usr/lib/qt6/bin/qsb` compile OK, `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests the smooth ASCII painting wave with `>ascii` and wallpaper switches.

## [T-048] 2026-12-13 — GPU `ShaderEffect` (`.qsb`) Block-Decomposition Wallpaper Wave & WallItem Anchor Fix (`orion`)
- **Requested task:** Fix the non-rendering invisible `Canvas` wallpaper animation by moving to a real GPU fragment shader (`ShaderEffect` + compiled `.frag.qsb`) that visibly propagates an organic digital block-decomposition wave across the screen on all wallpaper/ASCII switches.
- **Solution summary:**
  - Created `assets/shaders/wallpaper_dissolve.frag` (`#version 440` Qt 6.12 `std140` fragment shader) and compiled `assets/shaders/wallpaper_dissolve.frag.qsb` with `/usr/lib/qt6/bin/qsb` (`6.12.1`): `96x54` digital block grid, dual random origins, cluster + per-cell hash noise, active decomposition front with horizontal RGB split, scanline flicker, and `m3primary` accent edge glow.
  - Replaced `Canvas` + `MultiEffect` in `modules/background/Wallpaper.qml` with `layer.effect: ShaderEffect` active strictly during `slide.masking` (`revealProgress < 1`, `0%` idle GPU cost).
  - Fixed `deleteBtn` anchor warning in `modules/nexus/common/WallItem.qml` (`parent.top` / `parent.right` instead of non-sibling `imgWrapper`).
- **Files touched:** `assets/shaders/wallpaper_dissolve.frag`, `assets/shaders/wallpaper_dissolve.frag.qsb`, `modules/background/Wallpaper.qml`, `modules/nexus/common/WallItem.qml`, `docs/plans/071-claude-gpu-shader-wallpaper-dissolve.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/071-claude-gpu-shader-wallpaper-dissolve.md` | `docs/ai-trace.md#t-048` | Commits: `1626fb28` (superseding `9ce8bac0`, `3c683c6e`, `cda8cbf4`)
- **Verification:** `/usr/lib/qt6/bin/qsb` compile OK, `./tools/check-gates.sh` (pass: 59 QML, 5 bash, 2 Lua), `caelestia shell -r -d` (`Configuration Loaded`, 0 warnings/errors), live 10-frame PPM capture verified multi-frame GPU wave propagation (`5 -> 11625 -> 4924 -> 0` px across top wallpaper strip).
- **Next step:** User views the GPU block-decomposition wave on an empty desktop or when toggling `>ascii` / changing wallpapers.

## [T-047] 2026-12-13 — Fix Wallpaper `completed` Lifecycle & Multi-Seed Block-Propagation Dissolve (`orion`)
- **Requested task:** Escalate to Claude to fix why the organic block-propagation wallpaper transition wasn't playing at all and polish the digital decomposition effect across the screen.
- **Solution summary:**
  - Fixed the root cause in `modules/background/Wallpaper.qml`: `completed` was previously only set inside `if (source)` in `Component.onCompleted` (which was false while `path.txt` loaded asynchronously), preventing `anim.start()` from ever running. Replaced with per-slide `animate: current !== null` so the first wallpaper shows immediately and every subsequent change (ASCII toggle, Nexus, Launcher, Random, Upload) animates.
  - Upgraded the `Canvas` mask to an `80x45` nearest-neighbor grid (`layer.enabled: slide.masking`, `layer.smooth: false`) driven by 2–3 random wave seeds + per-cell noise with a glitching translucent leading front over `920 ms` and zero idle GPU cost.
- **Files touched:** `modules/background/Wallpaper.qml`, `docs/plans/070-claude-wallpaper-propagation-animation.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/070-claude-wallpaper-propagation-animation.md` | `docs/ai-trace.md#t-047` | Commits: `9ce8bac0` (superseding `cda8cbf4`, `3c683c6e`)
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests `>ascii` and wallpaper switches in Nexus/Launcher to confirm the multi-seed block propagation plays cleanly.

## [T-046] 2026-12-13 — Fix Canvas Mask Rendering for Organic Block-Propagation Wallpaper Dissolve (`orion`)
- **Requested task:** Fix the organic block-propagation wallpaper dissolve so the block wave actually renders smoothly instead of popping in abruptly at the end.
- **Solution summary:**
  - Restructured `imgComp` in `modules/background/Wallpaper.qml` to use an `Item { id: slide }` root with `Canvas { id: dissolveMask; visible: true }`, `ShaderEffectSource { id: maskSrc; sourceItem: dissolveMask; hideSource: true; live: true; smooth: false }`, and `CachingImage` as siblings, resolving Qt6's skipped `onPaint` on invisible `Canvas` items and eliminating the circular layer dependency.
  - Added single-shot `tryStart()` called from both `onStatusChanged` and `Component.onCompleted` so already-cached wallpapers also play the full `920 ms` propagation animation.
- **Files touched:** `modules/background/Wallpaper.qml`, `docs/plans/069-fix-canvas-mask-propagation.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/069-fix-canvas-mask-propagation.md` | `docs/ai-trace.md#t-046` | Commits: `3c683c6e`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests `>ascii` and wallpaper switches to confirm the organic block-propagation wave plays cleanly.

## [T-045] 2026-12-13 — Organic Digital Block-Propagation Wallpaper Dissolve (`orion`)
- **Requested task:** Replace the simple horizontal wallpaper wipe with an organic digital decomposition wave propagating across the entire screen on every wallpaper and ASCII toggle change.
- **Solution summary:**
  - Replaced the linear gradient mask in `modules/background/Wallpaper.qml` with a `64x36` nearest-neighbor `Canvas` mask (`dissolveMask`) driven by precomputed radial-distance + pseudo-random noise thresholds, creating a two-stage translucent-front digital block propagation over `920 ms` (`scale: 1.0` for razor-sharp ASCII alignment, `layer.enabled` disabled at rest).
- **Files touched:** `modules/background/Wallpaper.qml`, `docs/plans/068-organic-block-dissolve-wallpaper-transition.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/068-organic-block-dissolve-wallpaper-transition.md` | `docs/ai-trace.md#t-045` | Commits: `cda8cbf4`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests the digital block-propagation transition via `>ascii` and wallpaper switches.

## [T-044] 2026-12-13 — High-Detail TrueColor ASCII Wallpapers, Gradient-Dissolve Transition & Launcher/Nexus Controls (`orion`)
- **Requested task:** Convert wallpapers into high-detail TrueColor ASCII art, add a smooth gradient-dissolve transition on all wallpaper changes (from Nexus, Launcher, Random, or ASCII toggle), and make ASCII mode toggleable from both Nexus and the Launcher.
- **Solution summary:**
  - Created `tools/ascii-wallpaper.py` (Python 3 + Pillow, zero extra packages): Sobel edge-aware + dense luminance-ramp TrueColor/Mono ASCII renderer with pre-rendered `CaskaydiaCove Nerd Font Mono` glyph masks, atomic PNG output, and instant SHA-1 cache hits in `~/.cache/orion/ascii-wallpapers/`.
  - Persisted `asciiWallpaper`, `asciiDensity` (`high`), and `asciiColorMode` (`truecolor`) in `services/OrionConfig.qml` and wired automatic cached ASCII generation + `toggleAscii()` IPC in `services/Wallpapers.qml`.
  - Upgraded `modules/background/Wallpaper.qml` with a feathered horizontal gradient-dissolve wipe (`MultiEffect` mask) + subtle `1.035 -> 1.0` scale settle (`layer.enabled` auto-disabled when idle for 0 GPU overhead).
  - Added the `ASCII wallpaper` toggle in `modules/nexus/pages/WallpaperAndStyle.qml` and the built-in `Toggle ASCII Wallpaper` action (`>ascii`) in `modules/launcher/services/Actions.qml`.
- **Files touched:** `tools/ascii-wallpaper.py`, `services/OrionConfig.qml`, `services/Wallpapers.qml`, `modules/background/Wallpaper.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `modules/launcher/services/Actions.qml`, `docs/plans/066-ascii-wallpaper-engine.md`, `docs/plans/067-wallpaper-dissolve-and-ascii-ui.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plans: `066`, `067` | `docs/ai-trace.md#t-044` | Commits: `eaffefda`, `a86b762c`
- **Verification:** `python3 tools/ascii-wallpaper.py` live benchmark (`1920x1080` TrueColor PNG in `1.38s` cold), `./tools/check-gates.sh` (pass: 59 QML, 5 bash, 2 Lua), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors), `qs -c caelestia ipc show` confirms `wallpaper.toggleAscii()`.
- **Next step:** User tests toggling ASCII mode from Nexus and Launcher (`>ascii`) and switching wallpapers to inspect the gradient-dissolve transition.

## [T-043] 2026-12-13 — Delete Local Wallpapers in Nexus & Remove Redundant Browse Button (`orion`)
- **Requested task:** Allow deleting local wallpapers directly from Nexus, and remove the redundant `Browse` button so only `Upload` and `Random` remain.
- **Solution summary:**
  - Added `deleteWallpaper(path)` in `services/Wallpapers.qml` restricted via `realpath` strictly to files inside `Paths.wallsdir`, falling back to the next remaining wallpaper (or `fallback`) if the active wallpaper is deleted.
  - Added a hover-revealed circular delete button with 2-click inline confirmation (3 s auto-reset) to `modules/nexus/common/WallItem.qml` and wired it on local wallpapers in `WallpaperSelect.qml` and `WallpaperCategory.qml`.
  - Removed the `Browse` button (and `browseDialog`) from `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`, promoting `Upload` to the primary Filled button next to `Random`.
- **Files touched:** `services/Wallpapers.qml`, `modules/nexus/common/WallItem.qml`, `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`, `modules/nexus/pages/wallandstyle/WallpaperCategory.qml`, `docs/plans/064-nexus-delete-wallpaper.md`, `docs/plans/065-remove-browse-wallpaper-button.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plans: `064`, `065` | `docs/ai-trace.md#t-043` | Commits: `c5bc5a4e`, `0a61cd6d`
- **Verification:** `./tools/check-gates.sh` (pass: 57 QML, 5 bash, 2 Lua), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User verifies deleting a wallpaper and using the simplified `Upload` + `Random` bar in Nexus.

## [T-042] 2026-12-13 — Upload Custom Wallpapers from Nexus (`orion`)
- **Requested task:** Re-add the ability to upload/import custom image wallpapers from Nexus into the local wallpapers library without video wallpaper complexity.
- **Solution summary:**
  - Added `importWallpaper(path)` and `importProc` (`Process` + `StdioCollector`) in `services/Wallpapers.qml` to copy any picked image into `Paths.wallsdir` (avoiding overwrites with a timestamp prefix if the filename exists) and apply the copied wallpaper immediately.
  - Added an `Upload` tonal `IconTextButton` with Orion's native `FileDialog` (filtered to `Images.validImageExtensions`) between `Browse` and `Random` in `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`.
- **Files touched:** `services/Wallpapers.qml`, `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`, `docs/plans/063-nexus-upload-wallpaper.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/063-nexus-upload-wallpaper.md` | `docs/ai-trace.md#t-042` | Commits: `85b22f8c`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User opens Nexus -> Wallpaper & style -> Wallpapers and tests uploading an image.

## [T-041] 2026-12-13 — Match Orion Glass Transparency & Card-Only Blur on Session ConfirmModal (`orion`)
- **Requested task:** Match the session confirmation modal surface transparency and frosted-glass blur to the rest of Orion Shell without blurring the entire desktop background.
- **Solution summary:**
  - Removed `caelestia-session-confirm-noblur` from `hypr/hyprland.lua` so the modal inherits `caelestia-blur` (`blur = true, ignore_alpha = 0.15`).
  - Lowered the fullscreen scrim in `modules/session/ConfirmModal.qml` to `alpha = 0.12` (below `ignore_alpha = 0.15` so the desktop stays crisp) while switching the card to `Colours.tPalette.m3surface` and the inner steps card to `Colours.tPalette.m3surfaceContainer` so Hyprland blurs only the translucent modal card using Orion's global transparency setting.
- **Files touched:** `hypr/hyprland.lua`, `modules/session/ConfirmModal.qml`, `docs/plans/062-orion-glass-session-modal.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/062-orion-glass-session-modal.md` | `docs/ai-trace.md#t-041` | Commits: `877cb5d7`
- **Verification:** `./tools/check-gates.sh` (pass), `hyprctl reload` (`ok`, 0 configerrors), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User validates the translucent glass look on both normal confirmation and Hibernate diagnostic modals.

## [T-040] 2026-12-13 — Polish Session ConfirmModal, Disable Fullscreen Blur & Close on Arch Wiki (`orion`)
- **Requested task:** Remove heavy fullscreen blur behind the session confirmation modal, refine the card visual design, fix button overflow in the Hibernate diagnostic view, and close the modal automatically when clicking Arch Wiki.
- **Solution summary:**
  - Added `caelestia-session-confirm-noblur` (`blur = false`) in `hypr/hyprland.lua` so the desktop stays crisp behind a light `0.36` scrim instead of matching the wildcard `^caelestia-.*$` blur rule.
  - Redesigned `modules/session/ConfirmModal.qml`: centered vertical `360px` card with equal-width buttons for normal confirmations; `480px` diagnostic card for Hibernate with 3 inline `StatusChip` pills (with check/cancel icons), compact `Wiki`/`Copy` controls inside the steps box header, and a clean 2-button footer (`Hibernate anyway` + `Close`) with zero overflow.
  - Updated `SessionModal.openArchWiki()` in `services/SessionModal.qml` to call `close()` right after launching `xdg-open`.
- **Files touched:** `hypr/hyprland.lua`, `modules/session/ConfirmModal.qml`, `services/SessionModal.qml`, `docs/plans/059-polish-session-confirm-modal.md`, `docs/plans/060-close-modal-on-arch-wiki.md`, `docs/plans/061-fix-modal-badge-implicit-size.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plans: `059`, `060`, `061` | `docs/ai-trace.md#t-040` | Commits: `15350272`, `5420ab4d`, `a72bacdb`
- **Verification:** `./tools/check-gates.sh` (pass), `hyprctl reload` (`ok`, 0 configerrors), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User validates the updated confirmation modal and Hibernate diagnostic card visually.

## [T-039] 2026-12-13 — Session Confirmation Modal & Hibernate Readiness Diagnostic (`orion`)
- **Requested task:** Add a confirmation modal for every session action (`Log out`, `Shut down`, `Hibernate`, `Reboot`), and for `Hibernate` check if hibernation resume is configured first — showing a diagnostic modal with what is missing and Arch setup steps when incomplete.
- **Solution summary:**
  - Created `services/SessionModal.qml` singleton holding confirmation modal state and an unprivileged `Process` check (`busctl CanHibernate`, `/sys/power/resume` + `/proc/cmdline`, `/etc/mkinitcpio.conf`, `swapon`) with `copyGuide()` (`wl-copy`) and `openArchWiki()` (`xdg-open`).
  - Created `modules/session/ConfirmModal.qml` (`WlrLayer.Overlay`, `WlrKeyboardFocus.Exclusive`) with dimmed backdrop, keyboard shortcuts (`Escape` cancel, `Enter` confirm when unblocked), diagnostic checklist + setup steps when hibernate is not configured, and clean confirmation buttons otherwise.
  - Wired all 4 buttons in `modules/session/Content.qml` to `SessionModal.requestAction(...)` and instantiated `Session.ConfirmModal {}` in `shell.qml`.
  - Follow-up fix (`41d216bf`) added missing `qs.components.containers` / `QtQuick.Layouts` imports, `MaterialIcon.fontStyle`, and `RowLayout` footers.
- **Files touched:** `services/SessionModal.qml`, `modules/session/ConfirmModal.qml`, `modules/session/Content.qml`, `shell.qml`, `docs/plans/057-session-confirm-and-hibernate-modal.md`, `docs/plans/058-fix-session-confirm-modal.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plans: `057`, `058` | `docs/ai-trace.md#t-039` | Commits: `42ddaff5`, `41d216bf`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User clicks each session button (especially `Hibernate`) to verify the confirmation modal and hibernate diagnostic card live.

## [T-038] 2026-12-13 — Unfolding Hover Labels on Session Buttons (`orion`)
- **Requested task:** Add a descriptive label that unfolds horizontally on hover to the right or left of each session button depending on the bar position (`OrionConfig.barOnRight`).
- **Solution summary:**
  - Added `labelText` (`Log out`, `Shut down`, `Hibernate`, `Reboot`) to each `SessionButton` in `modules/session/Content.qml`.
  - Added an animated unfolding `StyledRect` pill (`labelPill`) inside `SessionButton` positioned strictly via `x:` (no dynamic `anchors.left`/`right`), expanding rightward when `OrionConfig.barOnRight` is true and leftward otherwise.
- **Files touched:** `modules/session/Content.qml`, `docs/plans/056-session-button-hover-labels.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/056-session-button-hover-labels.md` | `docs/ai-trace.md#t-038` | Commits: `1e6a3f39`
- **Verification:** `./tools/check-gates.sh` (pass, including zero dynamic anchors check), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User tests hover labels on both bar positions (left and right).

## [T-037] 2026-12-13 — Hide Volume/Brightness OSD While Session Menu Is Open (`orion`)
- **Requested task:** Prevent the volume and brightness OSD sliders from appearing next to the power/session menu when it is open.
- **Solution summary:**
  - Updated `shouldBeActive` in `modules/osd/Wrapper.qml` to require `!(screenState.session && Config.session.enabled)` (matching the existing `utilities` guard).
  - Guarded `showOsd` in `modules/drawers/Interactions.qml` (both sidebar branches) with `!screenState.session` so moving the cursor toward the session menu does not trigger OSD hover state.
- **Files touched:** `modules/osd/Wrapper.qml`, `modules/drawers/Interactions.qml`, `docs/plans/055-hide-osd-during-session.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/055-hide-osd-during-session.md` | `docs/ai-trace.md#t-037` | Commits: `933a137c`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Next step:** User confirms opening the session menu shows only the session actions without volume/brightness sliders.

## [T-036] 2026-12-13 — Clean Power-Key Session Menu via User `systemd-inhibit` & Debounced Toggle (`orion`)
- **Requested task:** Make a short press of the physical laptop power button open (and close) the Orion session menu without installing any extra packages and without creating `/etc/` drop-ins or using `sudo`.
- **Solution summary:**
  - Added a user-level `systemd-inhibit --what=handle-power-key --mode=block sleep infinity` `Process` inside `modules/ServiceLoader.qml` so `systemd-logind` ignores short power-key presses while Orion Shell is running (automatically released when the shell exits).
  - Added `toggleDebounced(drawer: string)` (400 ms debounce window) to `IpcHandler { target: "drawers" }` in `modules/Shortcuts.qml` to prevent double-toggles when laptops emit duplicate `KEY_POWER` events from both `Power Button` and `Intel HID 5 button array`.
  - Bound `XF86PowerOff` in `hypr/hyprland.lua` (`{ locked = true }`) to `qs -c caelestia ipc call drawers toggleDebounced session`.
- **Files touched:** `modules/ServiceLoader.qml`, `modules/Shortcuts.qml`, `hypr/hyprland.lua`, `docs/plans/054-clean-power-key-session-menu.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** Plan: `docs/plans/054-clean-power-key-session-menu.md` | `docs/ai-trace.md#t-036` | Commits: `63c7ce7a`
- **Verification:** `./tools/check-gates.sh` (pass: 50 QML, 5 bash, 2 Lua), `hyprctl reload` (`ok`, 0 configerrors), `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors), `systemd-inhibit --list` shows `Orion Shell` blocking `handle-power-key`, live IPC smoke test (`0 -> 1 -> 1 [debounced] -> 0`).
- **Next step:** User confirms a physical short press of the power button opens and closes the session menu cleanly.

## [T-035] 2026-12-13 — Clean Revert of Session Tooltips, Power Key & Collab Log (Keeping Super+T Fix) (`orion`)
- **Requested task:** Revert all recent direct-model changes (session tooltips, power key bindings, logind drop-in, uncommitted edits, collab log) while keeping only the `Super + T` terminal detection fix (`1e525ab6`).
- **Solution summary:**
  - Discarded uncommitted working-tree edits in `hypr/hyprland.lua`, `modules/Shortcuts.qml`, and `modules/session/Content.qml`.
  - Cleanly reverted `c415911f` and `aafd4e8a` and removed `docs/collab-log.md` in `3b0ffb0d`, leaving `1e525ab6` (`in_path()` in `hypr/hyprland.lua`) as the sole net code diff since `442d0b2f`.
  - Reloaded Hyprland (`ok`, 0 configerrors) and `caelestia shell -r -d` (`Configuration Loaded`, 0 log errors).
- **Files touched:** `assets/logind.conf.d/10-orion-power-key.conf` (deleted), `docs/collab-log.md` (deleted), `hypr/hyprland.lua`, `install.sh`, `modules/session/Content.qml`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-035` | Commits: `3b0ffb0d`
- **Verification:** `./tools/check-gates.sh` (pass: 50 QML, 5 bash, 2 Lua), `hyprctl reload` (`ok`), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** Optional user-run `sudo rm -f /etc/systemd/logind.conf.d/10-orion-power-key.conf && sudo systemctl kill -s HUP systemd-logind` to restore default system power-key handling.

## [T-034] 2026-12-09 — Wallpaper Upload & Video Experiments (Reverted), Super+T Terminal Fix (`orion`)
- **Requested task:** Let Nexus upload custom wallpapers and support animated video wallpapers; then fix Super+T / Super+Return doing nothing. The user later asked to remove all wallpaper changes and keep only the terminal fix.
- **Solution summary:**
  - Upload from Nexus (Wallpaper & style → Wallpapers → Upload) copied the image into `Paths.wallsdir` and applied it. Implemented in `ad2649db`, reverted in `ac56b892`.
  - Video wallpapers (mp4/webm/mkv/mov) rendered with QtMultimedia; videos bypass the `caelestia` CLI (images only) and use an ffmpeg first frame for colours. Implemented in `f1115e30`, reverted and re-applied several times, finally removed in `ac56b892`.
  - Playback was choppy: AV1 3840x2160 60 fps is decoded in software (quickshell ~400% CPU vs ~10% with a still image). Hardware decode needs `intel-media-driver`, which is not installed.
  - Super+T / Super+Return did nothing because `os.execute` does not work in the Hyprland 0.57 Lua runtime, so `pick_terminal()` always fell back to the missing `xterm`. Fixed in `1e525ab6` by searching `PATH` with `io.open`. This is the only code change that remains.
  - Outside the repo: installed `qt6-multimedia-ffmpeg` (user, with sudo); reset the default wallpaper to `assets/wallpaper.webp`; created `~/.config/foot/foot.ini` with `font=monospace:size=12` so foot opens at a readable size.
- **Files touched:** `hypr/hyprland.lua`; the wallpaper files were touched and then restored by the revert commits; `docs/plans/051-nexus-upload-wallpaper.md`, `docs/plans/052-video-wallpapers.md`, `docs/plans/053-hypr-terminal-detection-fix.md`, `docs/ai-trace.md`, `docs/DEVLOG.md`.
- **Traceability:** Plans: `051` (reverted), `052` (reverted), `053` (kept) | Trace: `T-034` in `docs/ai-trace.md` | Commits: `ad2649db`, `f1115e30`, `56a0b3d1`, `64431456`, `ac56b892`, `1e525ab6`
- **Verification:** `./tools/check-gates.sh` (pass on each code commit); `hyprctl configerrors` (empty after reload); the `foot` picker resolves `foot` when evaluated in Hyprland; `git diff 442d0b2f HEAD -- . ':!hypr'` is empty. Super+T has not been confirmed by a real key press.
- **Next step:** User presses Super+T to confirm the terminal opens. If video wallpapers are wanted again, install `intel-media-driver` and follow the prerequisites in `docs/plans/052-video-wallpapers.md`.

## [T-033] 2026-12-09 — Faster Shortcuts (Direct Quickshell IPC) & foot as Default Terminal (`orion`)
- **Requested task:** Fix sluggish launcher/dashboard/terminal shortcuts without depending on a specific app, and make `foot` the default terminal.
- **Solution summary:**
  - Replaced every `caelestia shell ...` bind in `hypr/hyprland.lua` with `qs -c caelestia ipc call ...` (measured about 0.68s -> 0.12s per shortcut, since the Python CLI startup was the cost); native Hyprland binds were already instant.
  - Terminal binds now use `pick_terminal()` (foot, ghostty, kitty, alacritty, wezterm, konsole, gnome-terminal, xterm; first installed wins, resolved at config load) instead of a hardcoded app (`perf` commit, then `feat(hypr): prefer foot`).
  - `install.sh` now installs `foot` as a regular dependency (`adf456d0`); an earlier resident-ghostty experiment was reverted because it left a windowless daemon that blocked new windows.
- **Files touched:** `hypr/hyprland.lua`, `install.sh`, `docs/plans/049-installer-terminal-agnostic.md`, `docs/plans/050-foot-default-terminal.md`, `docs/DEVLOG.md`.
- **Traceability:** Plans: `049`, `050` | Commits: `290bdf9c`, `adf456d0`, plus the two `hypr` commits on top of `80d74a6b`
- **Verification:** `./tools/check-gates.sh` (pass), `hyprctl reload` (ok), `foot` window opened via `hl.dsp.exec_cmd`.
- **Next step:** User validates shortcut speed after relogin and removes ghostty if desired.

## [T-032] 2026-12-09 — Self-Contained Repo: Bundled Hyprland Config, Wallpapers & Arch install.sh (`orion`)
- **Requested task:** Make `JarolRojas/orion-shell` a single self-owned repository that can be cloned and installed on any new Arch laptop, without separate config files.
- **Solution summary:**
  - Moved `hyprland.lua` and `orion_snap.lua` into `hypr/` and symlinked `~/.config/hypr/*.lua` to them so every Hyprland change is versioned; bundled the 7 default wallpapers in `assets/wallpapers/` (`3b580004`).
  - Added `install.sh` (`--update`, `--uninstall`, `--skip-deps`, `--skip-build`, `--rebuild`): installs official and AUR dependencies, builds plugin/extras from this repo when needed, backs up and symlinks `~/.config/quickshell/caelestia` and Hyprland configs, copies wallpapers, and live-reloads (`8aa3732e`, `26e1d72d`).
- **Files touched:** `hypr/hyprland.lua`, `hypr/orion_snap.lua`, `assets/wallpapers/*.jpg`, `install.sh`, `docs/plans/048-standalone-installer.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-032` | Plan: `048` | Commits: `3b580004`, `8aa3732e`, `26e1d72d`
- **Verification:** `./tools/check-gates.sh` (pass, 5 scripts, 2 Lua files), `install.sh --help`, `hyprctl reload` (ok, 0 configerrors) with live symlinks.
- **Next step:** On a new laptop: `git clone -b orion https://github.com/JarolRojas/orion-shell.git ~/orion-shell && cd ~/orion-shell && ./install.sh`.

## [T-031] 2026-12-09 — Align Shortcut Clipboard Popout With Taskbar Button Position (`orion`)
- **Requested task:** Open the shortcut-triggered (`Super + Shift + V`) Clipboard popout at the exact same bottom-right position next to the taskbar as hovering the taskbar button.
- **Solution summary:**
  - Added `clipboardCenter` property in `modules/bar/popouts/Wrapper.qml` (falling back to `root.screen.height` so `ClipWrapper` clamps to the bottom edge next to the taskbar) and bound it live from `clipboardBtn` in `modules/bar/Bar.qml` (`82e27b9d`).
- **Files touched:** `modules/bar/Bar.qml`, `modules/bar/popouts/Wrapper.qml`, `docs/plans/047-align-clipboard-shortcut-position.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-031` | Plan: `047` | Commits: `82e27b9d`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`), live `clipboard toggle` smoke test (0 log warnings/errors).
- **Next step:** User validates `Super + Shift + V` alignment on Arch + Hyprland.

## [T-030] 2026-12-09 — Fix ClipboardPopout Real Width (Item Root) & Compact Height (`orion`)
- **Requested task:** Make the Clipboard popout genuinely wider and less tall.
- **Solution summary:**
  - Switched `modules/bar/popouts/ClipboardPopout.qml` root from `ColumnLayout` (which overrode `implicitWidth` with its children's ~220px natural width) to `Item` with `implicitWidth: 460` and `implicitHeight: layout.implicitHeight` wrapping an inner `ColumnLayout`, lowered max list height to `300px` (`110px` empty), set thumbnails to `96x60`, and text preview to `2` lines (`e9b59efa`).
- **Files touched:** `modules/bar/popouts/ClipboardPopout.qml`, `docs/plans/046-fix-clipboard-popout-real-width-and-height.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-030` | Plan: `046` | Commits: `e9b59efa`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`), live `clipboard toggle` smoke test (0 log warnings/errors).
- **Next step:** User validates the real `460px` wide × compact height Clipboard popout on Arch + Hyprland.

## [T-029] 2026-12-09 — Fix Super+Shift+V Popout Outside Taskbar & Widen Clipboard Popout (`orion`)
- **Requested task:** Fix `Super + Shift + V` only opening the Clipboard popout when the cursor was hovering over the taskbar, and widen the Clipboard popout further.
- **Solution summary:**
  - Guarded `Interactions.qml` `onPositionChanged` (line 261) with `!(popouts.currentName === "clipboard" && popouts.shortcutOpen)` so shortcut-opened Clipboard stays visible when the cursor is anywhere outside the bar/popout, while still closing on `Escape`, outside click (`HyprlandFocusGrab`), item copy, or `Super + Shift + V` (`4c56f050`).
  - Widened `modules/bar/popouts/ClipboardPopout.qml` from `420px` to `540px` and image thumbnails from `84x56` to `112x70` (`4c56f050`).
- **Files touched:** `modules/drawers/Interactions.qml`, `modules/bar/popouts/ClipboardPopout.qml`, `docs/plans/045-fix-clipboard-shortcut-and-widen-popout.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-029` | Plan: `045` | Commits: `4c56f050`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates `Super + Shift + V` from anywhere on screen and the wider `540px` Clipboard popout.

## [T-028] 2026-12-09 — Enlarge Clipboard Popout Dimensions & Image Previews (`orion`)
- **Requested task:** Make the Clipboard popout slightly larger so items and previews are easier to read.
- **Solution summary:**
  - Updated `modules/bar/popouts/ClipboardPopout.qml` (`347e9f41`): width `340 -> 420`, list height range `64..340 -> 120..460` (empty `110 -> 140`), image thumbnails `64x42 -> 84x56`, and text preview `maximumLineCount: 2 -> 3`.
- **Files touched:** `modules/bar/popouts/ClipboardPopout.qml`, `docs/plans/044-enlarge-clipboard-popout.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-028` | Plan: `044` | Commits: `347e9f41`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates the larger popout dimensions on Arch + Hyprland.

## [T-027] 2026-12-09 — Full Clipboard History Suite (Text + Images, Taskbar Icon, Popout, Super+Shift+V & Nexus Settings) (`orion`)
- **Requested task:** Build a full Clipboard History system supporting both text and images, accessible via a conflict-free shortcut (avoiding `Super + V`), a dedicated taskbar icon with popout UI, and configurable parameters in Nexus settings (history limit, image saving/previews, taskbar visibility, clear/reset).
- **Solution summary:**
  - Created executable `tools/clipboard-helper.sh` wrapping `cliphist` + `wl-copy` with `store`, `list` (JSON output + cached thumbnails in `/tmp/orion-clip-thumbs/`), `copy`, `delete`, and `wipe`, and added persisted clipboard settings (`clipboardEnabled`, `clipboardShowInBar`, `clipboardSaveImages`, `clipboardShowImagePreviews`, `clipboardMaxItems`, `clipboardCloseOnCopy`) to `services/OrionConfig.qml` (`40733e55`).
  - Built `services/Clipboard.qml` singleton managing live `wl-paste --type text` and `--type image` watchers dynamically synchronized with `OrionConfig`, exposing `IpcHandler { target: "clipboard" }` (`toggle`, `open`, `refresh`, `wipe`, `count`), and preloaded it in `modules/ServiceLoader.qml` (`185fd6fd`).
  - Built `modules/bar/popouts/ClipboardPopout.qml` (search bar, All/Text/Images filter chips, image thumbnails, click-to-copy, item delete, wipe all, empty/paused state), added the taskbar clipboard icon pill in `modules/bar/Bar.qml`, wired `PopoutState.shortcutOpen` + `HyprlandFocusGrab` + `WlrKeyboardFocus.OnDemand` in `Wrapper.qml`, `Content.qml`, and `Interactions.qml` (`b6743730`, `9b304cd0`, `f35d14fc`, `362df19c`).
  - Added the **Clipboard** configuration section in `modules/nexus/pages/ServicesPage.qml` (5 toggles, `10–500` history limit stepper, clear history, reset defaults) (`9b304cd0`) and bound `Super + Shift + V` to `caelestia shell clipboard toggle` in `~/.config/hypr/hyprland.lua`.
- **Files touched:** `~/.config/hypr/hyprland.lua`, `tools/clipboard-helper.sh`, `services/OrionConfig.qml`, `services/Clipboard.qml`, `modules/ServiceLoader.qml`, `modules/bar/Bar.qml`, `modules/bar/popouts/ClipboardPopout.qml`, `modules/bar/popouts/Content.qml`, `modules/bar/popouts/PopoutState.qml`, `modules/bar/popouts/Wrapper.qml`, `modules/drawers/Interactions.qml`, `modules/nexus/pages/ServicesPage.qml`, `docs/plans/038..043-*.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-027` | Plans: `038`, `039`, `040`, `041`, `042`, `043` | Commits: `40733e55`, `185fd6fd`, `b6743730`, `9b304cd0`, `f35d14fc`, `362df19c`
- **Verification:** `luac -p` + `hyprctl reload` (`ok`, 0 configerrors), `./tools/check-gates.sh` (pass: 49 QML files, 4 bash scripts), `caelestia shell -r -d` (`Configuration Loaded`), `pgrep -af wl-paste` (both text & image watchers active), live `caelestia shell clipboard toggle` open/close smoke test (0 warnings/errors in log).
- **Next step:** User validates Clipboard History (`Super + Shift + V`, taskbar icon hover, copying text & images, Nexus -> Services -> Clipboard settings) on Arch + Hyprland.

## [T-026] 2026-12-09 — Reset Picker Selection on Region Switch & Icon Notification Actions With Tooltips (`orion`)
- **Requested task:** Reset any existing selection when switching back to `Region` mode from `Fullscreen` (or `Window`), and replace truncated notification action text with crisp icons plus hover tooltips.
- **Solution summary:**
  - Updated `applyMode()` in `modules/areapicker/Picker.qml` to unconditionally clear `onClient`, `hasSelection`, `rsx`, `rsy`, `sw`, `sh` when entering `region` mode and call `updateCursor(mouseX, mouseY)` (`a76764f6`).
  - Upgraded `modules/notifications/Notification.qml` to map recognized action identifiers (`edit`, `open`, `folder`, `copy`, `delete`) to Material symbols inside `ButtonBase` and display a floating Material 3 `ActionTooltip` pill (`m3inverseSurface` / `m3inverseOnSurface`) on hover for icon actions, `Dismiss`, `Copy`, and any truncated text action; shortened `tools/screenshot-finish.sh` body copy to `Saved & copied to clipboard` (`14111809`).
- **Files touched:** `modules/areapicker/Picker.qml`, `modules/notifications/Notification.qml`, `tools/screenshot-finish.sh`, `docs/plans/036-reset-selection-on-mode-switch.md`, `docs/plans/037-notification-icon-actions-and-tooltips.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-026` | Plans: `036`, `037` | Commits: `a76764f6`, `14111809`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`), live `notify-send -A edit -A open -A folder` smoke test (0 log warnings/errors).
- **Next step:** User validates mode-switch reset and icon notification actions + hover tooltips on Arch + Hyprland; ready to build Clipboard History (`cliphist` + `wl-paste`) next.

## [T-025] 2026-12-09 — Fix Screenshot Unfreeze Blur, Clean Re-Freeze & High-Contrast Toolbar Selection (`orion`)
- **Requested task:** Fix full-screen blur when toggling Freeze off during `Super + Shift + S` screenshot capture and make the selected toolbar option visibly stand out.
- **Solution summary:**
  - Added `caelestia-area-picker-noblur` (`blur = false`) in `~/.config/hypr/hyprland.lua` so Hyprland's generic `^caelestia-.*$` Kawase blur no longer blurs the desktop behind the live `area-picker` tint when Freeze is off.
  - Added `hidingForCapture`, `refreezing`, `refreezeTimer` (`60ms`), and `toggleFreeze()` in `modules/areapicker/Picker.qml` so toggling Freeze back on hides overlay/toolbar before `ScreencopyView` grabs the frame (`b391c3c0`).
  - Upgraded `ToolbarButton` contrast: selected (`checked`) options use solid `m3primary` / `m3onPrimary`, primary `Capture` CTA uses `m3tertiary` / `m3onTertiary`, unselected buttons use `m3onSurfaceVariant` with hover highlight and `CAnim`, and the toolbar/badge pills use `Qt.alpha(m3surfaceContainer, 0.92)` (`b391c3c0`).
- **Files touched:** `~/.config/hypr/hyprland.lua`, `modules/areapicker/Picker.qml`, `docs/plans/035-picker-refreeze-and-toolbar-contrast.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-025` | Plan: `035` | Commits: `b391c3c0`
- **Verification:** `luac -p` + `hyprctl reload` (`ok`, 0 configerrors), `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 log warnings/errors).
- **Next step:** User validates crisp unfreeze/re-freeze and clear active button highlight on Arch + Hyprland; then proceed to Clipboard History (`cliphist` + `wl-paste`).

## [T-024] 2026-12-09 — macOS-Style Screenshot Suite, Fine-Tune Overlay, Auto Save+Clipboard & Utilities Card (`orion`)
- **Requested task:** Bind `Print` (`Impr Pant`) to screenshots, add a macOS-style floating toolbar to choose Region / Window / Fullscreen and toggle Freeze live, allow fine-tuning selection before capture, auto-save + copy to clipboard + show preview notification with actions instead of forcing `swappy` every time, and expose quick screenshot actions in `Super + U` (Utilities).
- **Solution summary:**
  - Added `hl.bind("Print", hl.dsp.exec_cmd("caelestia shell picker openFreeze"))` in `~/.config/hypr/hyprland.lua` and reloaded Hyprland (`ok`, 0 errors).
  - Created executable `tools/screenshot-finish.sh` supporting `save-copy`, `edit`, and `copy` modes: saves PNGs to `~/Pictures/Screenshots/screenshot-YYYYMMDD-HHMMSS.png`, copies to Wayland clipboard via `wl-copy`, and fires a `notify-send` preview notification with interactive `Edit` (`swappy`), `Open` (`xdg-open`), and `Folder` actions (`2563547b`).
  - Upgraded `modules/areapicker/AreaPicker.qml` (`openWindow`, `openFullscreen` IPCs + `initialMode`) and `modules/areapicker/Picker.qml` with a macOS-style bottom pill toolbar (Region / Window / Screen, live Freeze toggle, Edit, Capture, Cancel), interactive selection fine-tuning (8 resize handles, drag-to-move, live `WxH` badge, `Enter` / double-click / `E` / `F` shortcuts), and `tools/screenshot-finish.sh` integration (`7a784688`, `c675082e`).
  - Added `modules/utilities/cards/Screenshot.qml` and wired it into `modules/utilities/Content.qml` (`z: 2`, `enabledCards`, `nonAnimHeight`) with a 4-mode `SplitButton` that closes Utilities cleanly before launching the picker (`10b6ba5e`).
- **Files touched:** `~/.config/hypr/hyprland.lua`, `tools/screenshot-finish.sh`, `modules/areapicker/AreaPicker.qml`, `modules/areapicker/Picker.qml`, `modules/utilities/cards/Screenshot.qml`, `modules/utilities/Content.qml`, `docs/plans/031..034-*.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-024` | Plans: `031`, `032`, `033`, `034` | Commits: `2563547b`, `7a784688`, `c675082e`, `10b6ba5e`
- **Verification:** `./tools/check-gates.sh` (pass: 43 QML files, 3 bash scripts), `caelestia shell -r -d` (`Configuration Loaded`), `qs -c caelestia ipc show` (all 6 `picker` targets active), Utilities open/close smoke test (0 log warnings/errors).
- **Next step:** User tests `Print` / `Super + Shift + S` and `Super + U` -> Screenshot on Arch + Hyprland; next queued feature is Clipboard History (`cliphist` + `wl-paste`).

## [T-023] 2026-12-09 — Click Active Media App Button to Focus & Raise Window (`orion`)
- **Requested task:** Clicking the active app half of the Media player `SplitButton` should jump to that app's window and bring it above other windows when floating.
- **Solution summary:**
  - Added `Hypr.focusWindow(address, bringToTop)` and `Hypr.focusPlayer(desktopEntry, identity, displayName)` in `services/Hypr.qml` matching exact/substring `class`/`initialClass` and dispatching `hl.dsp.focus({ window })` + `hl.dsp.window.bring_to_top()` for floating windows (`a3d25da0`).
  - Passed `screenState` to `LyricsAndSelector` in `modules/dashboard/Media.qml`, enabled `SplitButton`'s `stateLayer`, and wired `stateLayer.onClicked` to focus/raise the active player (falling back to MPRIS `raise()`) and close the dashboard (`a3d25da0`).
- **Files touched:** `services/Hypr.qml`, `modules/dashboard/Media.qml`, `modules/dashboard/media/LyricsAndSelector.qml`, `docs/plans/030-focus-active-media-player-window.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-023` | Plan: `030` | Commits: `a3d25da0`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User tests clicking the active app name/icon in `Super + C` -> Media (both across workspaces and with floating windows).

## [T-022] 2026-12-09 — Set Duck GIF as Default Dashboard Mascot (`orion`)
- **Requested task:** Set the user's `duck.gif` as the default Dashboard/Media mascot.
- **Solution summary:**
  - Updated `OrionConfig.defaultMediaGif` to `root:/assets/mascots/duck.gif`, placed `Duck` first in `builtinMediaGifs`, seeded `GlobalConfig.paths.mediaGif` on first-run `orion.json` creation, updated `Reset mascot` copy in `DashboardPanel.qml`, and activated `Duck` live (`918e8f9a`).
- **Files touched:** `services/OrionConfig.qml`, `modules/nexus/pages/panels/DashboardPanel.qml`, `docs/plans/029-default-mascot-duck.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-022` | Plan: `029` | Commits: `918e8f9a`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, `active=root:/assets/mascots/duck.gif`).
- **Next step:** Ready for user's next customization or `git push` to `origin/orion` (30 commits ahead).

## [T-021] 2026-12-09 — Native 1.0x Mascot GIF Speed in Dashboard & Media (`orion`)
- **Requested task:** Match the mascot GIF playback speed in the floating Dashboard and Media tabs to the faster, natural speed shown in Nexus settings.
- **Solution summary:**
  - Removed the `Audio.beatTracker.bpm / Config.general.mediaGifSpeedAdjustment` (`~0.4x`) slowdown in `modules/dashboard/dash/Media.qml` and `modules/dashboard/media/LyricsAndSelector.qml` so mascot GIFs play at their native `1.0x` speed (`115a1bd5`).
- **Files touched:** `modules/dashboard/dash/Media.qml`, `modules/dashboard/media/LyricsAndSelector.qml`, `docs/plans/028-natural-mascot-gif-speed.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-021` | Plan: `028` | Commits: `115a1bd5`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates smooth `1.0x` mascot speed in `Super + C` -> Dashboard & Media.

## [T-020] 2026-12-09 — Replace Built-In Mascot GIFs With User-Downloaded Collection (`orion`)
- **Requested task:** Remove the 4 previously added mascot GIFs, keep only Caelestia's original `Bongo Cat` and `Kuru Kuru`, and bundle the user's 4 GIFs from `~/Descargas` (`duck.gif`, `cat_1.gif`, `cat_2.gif`, `lisa.gif`).
- **Solution summary:**
  - Replaced `assets/mascots/*.gif` with `duck.gif`, `cat_1.gif`, `cat_2.gif`, and `lisa.gif` (`96b0e2ef`) and updated `OrionConfig.builtinMediaGifs` in `services/OrionConfig.qml` (`51c3fd25`).
- **Files touched:** `assets/mascots/*`, `services/OrionConfig.qml`, `docs/plans/027-use-user-downloaded-mascot-gifs.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-020` | Plan: `027` | Commits: `96b0e2ef`, `51c3fd25`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User selects their favorite GIF in `Super + I` -> `Panels` -> `Dashboard` or clicks the mascot directly.

## [T-019] 2026-12-09 — Configurable Dashboard Mascot GIFs & Media Lyrics/Mascot Toggle (`orion`)
- **Requested task:** Make the Dashboard mascot GIF configurable with iconic music-dancing presets (e.g., Shuba Duck) plus custom user GIF uploads, and add a toggle in the Media tab to hide lyrics and display the beat-synced mascot GIF in their place.
- **Solution summary:**
  - Bundled 4 iconic transparent music-dancing GIFs in `assets/mascots/` (`shuba-duck.gif`, `kirby-jam.gif`, `toothless.gif`, `party-parrot.gif`) alongside `bongocat.gif` and `kurukuru.gif` (`d4fc7260`, `4c8781aa`).
  - Added `builtinMediaGifs`, persisted `customMediaGifs`, `showMediaLyrics`, quick cycling (`cycleMediaGif()`), and IPC handlers (`getMediaGif`, `setMediaGif`, `cycleMediaGif`, `resetMediaGif`, `getShowMediaLyrics`, `toggleMediaLyrics`) in `services/OrionConfig.qml` (`ad248979`, `33790bc8`).
  - Built the `Dashboard mascot` animated preset + custom `FileDialog` gallery and reset row in `modules/nexus/pages/panels/DashboardPanel.qml`, added click-to-cycle on the Dashboard mascot in `modules/dashboard/dash/Media.qml`, and added the header visibility toggle cross-fading between `LyricList` and the beat-synced mascot GIF in `modules/dashboard/media/LyricsAndSelector.qml` (`ad248979`, `33790bc8`).
- **Files touched:** `assets/mascots/*`, `services/OrionConfig.qml`, `modules/dashboard/dash/Media.qml`, `modules/dashboard/media/LyricsAndSelector.qml`, `modules/nexus/pages/panels/DashboardPanel.qml`, `docs/plans/025-configurable-dashboard-mascot-gifs.md`, `docs/plans/026-mascot-presets-and-media-lyrics-toggle.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-019` | Plans: `025`, `026` | Commits: `d4fc7260`, `ad248979`, `4c8781aa`, `33790bc8`
- **Verification:** `./tools/check-gates.sh` (pass, 38 QML files), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), live IPC `getMediaGif` + `getShowMediaLyrics` verified.
- **Next step:** User tests the 6 presets + custom GIF upload in `Super + I` -> `Panels` -> `Dashboard` and the Lyrics <-> Mascot toggle in `Super + C` -> `Media`.

## [T-018] 2026-12-09 — Fix Lyrics Play/Pause Loading Deadlock & App Icons in Media Selector (`orion`)
- **Requested task:** Fix dashboard lyrics getting stuck on "Loading lyrics..." after pausing/playing more than twice on the same song, and display each media player's real application icon in the player selector below lyrics.
- **Solution summary:**
  - Guarded `Lyrics.setTrack(...)` in `modules/dashboard/media/LyricList.qml` with a normalized `artist\0title\0album` deduplication key (ignoring `p.length` jitter, transient empty metadata, and already-loaded C++ singleton tracks when reopening the dashboard) and added `onLoadingChanged` state refresh (`547fab87`).
  - Added optional `imageIcon` support to `components/controls/MenuItem.qml`, `SplitButton.qml`, and `Menu.qml` (`IconImage` with `MaterialIcon` fallback), and wired `modules/dashboard/media/LyricsAndSelector.qml` to resolve real desktop app icons via `DesktopEntries.heuristicLookup` + `Quickshell.iconPath` with `"check"` trailing icon (`4a8e72fc`).
- **Files touched:** `modules/dashboard/media/LyricList.qml`, `components/controls/MenuItem.qml`, `components/controls/SplitButton.qml`, `components/controls/Menu.qml`, `modules/dashboard/media/LyricsAndSelector.qml`, `docs/plans/023-fix-lyrics-play-pause-stuck-loading.md`, `docs/plans/024-media-selector-app-icons.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-018` | Plans: `023`, `024` | Commits: `547fab87`, `4a8e72fc`
- **Verification:** `./tools/check-gates.sh` (pass, 32 QML files), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates Play/Pause stability on Spotify lyrics and app icons in `Super + C` -> Media tab.

## [T-017] 2026-12-09 — Interactive Taskbar Clock Calendar Popout (`orion`)
- **Requested task:** Show an interactive calendar popout when hovering over the clock/date on the taskbar, matching the exact design and morphing animation of the other taskbar popouts and the dashboard calendar.
- **Solution summary:**
  - Created `modules/bar/popouts/ClockCalendar.qml` replicating the dashboard Material 3 `MonthGrid` calendar (localized date subtitle, animated month switching via arrows/wheel, `MaterialShape.Sunny` + `Colouriser` today indicator, middle-click/title reset to today) without `ScreenState` coupling (`e114012b`, font builder fix `cf2e76a4`).
  - Registered `Popout { name: "clock" }` in `modules/bar/popouts/Content.qml` and added `id === "clock"` hover detection in `modules/bar/Bar.qml::checkPopout` (`e114012b`).
- **Files touched:** `modules/bar/popouts/ClockCalendar.qml`, `modules/bar/popouts/Content.qml`, `modules/bar/Bar.qml`, `docs/plans/021-taskbar-clock-calendar-popout.md`, `docs/plans/022-fix-clock-calendar-font-builder.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-017` | Plans: `021`, `022` | Commits: `e114012b`, `cf2e76a4`
- **Verification:** `./tools/check-gates.sh` (pass, 32 QML files), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** Fix Dashboard Lyrics stuck-on-loading after play/pause and add real app icons to the media player selector (`[T-018]`).

## [T-016] 2026-12-09 — Full System Health Audit & Cold-Boot `Hypr.usingLua` Sync Fix (`orion`)
- **Requested task:** Perform a full health audit across the shell, Hyprland config, IPC, scripts, and configs, and fix any issues found.
- **Solution summary:**
  - Verified all 31 QML files (`./tools/check-gates.sh`), Python helper (`py_compile` + live `--wallpaper` / `--restore`), Hyprland Lua configs (`luac -p` + `hyprctl configerrors`), keybinds, JSON configs, symlink, and all `orion` + `wallpaper` IPC endpoints.
  - Caught and fixed a cold-boot timing bug where saved Hyprland gaps (`3 / 6`), blur rules, and borders did not apply until a manual reload because `onCompleted`/`onLoaded` fired while `Hypr.usingLua` was still `false`: added `onUsingLuaChanged` handlers in `services/OrionConfig.qml` and `services/Colours.qml` (`efe751b0`).
- **Files touched:** `services/OrionConfig.qml`, `services/Colours.qml`, `docs/plans/020-sync-hypr-rules-on-using-lua-ready.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-016` | Plan: `020` | Commits: `efe751b0`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), live `hyprctl getoption` verified `gaps_in = 3`, `gaps_out = 6`, `active_border = ccadc9ea`, `inactive_border = 55434850` immediately on startup.
- **Next step:** Ready to push `12` local commits to `origin/orion` whenever the user approves.

## [T-015] 2026-12-09 — Fix Stale Hyprland Borders & Restore Race on Wallpaper Preview Cancel (`orion`)
- **Requested task:** Fix Hyprland window borders staying stuck on the previewed wallpaper's color when cancelling `>wallpaper` with `Escape` (and verify no other properties stay stuck).
- **Solution summary:**
  - Updated `services/Colours.qml::syncHyprBorders()` to read directly from `root.showPreview ? root.preview : root.current` instead of the intermediate `palette` binding so `onShowPreviewChanged` never sends stale preview border colors on cancel (`9c444888`).
  - Added `restoreAfterExit` in `services/Wallpapers.qml` so cancelling while `getPreviewColoursProc` is still mid-flight defers `--restore` until `onExited`, preventing in-flight terminal/GTK preview writes from racing past restore (`9c444888`).
- **Files touched:** `services/Colours.qml`, `services/Wallpapers.qml`, `docs/plans/019-fix-preview-cancel-borders-and-restore-race.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-015` | Plan: `019` | Commits: `9c444888`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates cancelling `>wallpaper` with `Escape` restores borders, terminal, GTK, and shell cleanly.

## [T-014] 2026-12-09 — Full System Theme Live Preview During Launcher `>wallpaper` Navigation (`orion`)
- **Requested task:** Update not only the shell bar/launcher but also Hyprland window borders, open terminals (Ghostty), and GTK / color-scheme apps in real time as the user moves through wallpapers in `>wallpaper`, reverting cleanly on cancel (`Escape`).
- **Solution summary:**
  - Updated `~/.config/hypr/hyprland.lua` to initialize active/inactive borders from `~/.config/hypr/scheme/current.lua` (`pcall(require, "scheme.current")`).
  - Added live `syncHyprBorders()` in `services/Colours.qml` (synced on load, preview, custom overrides, and Hyprland reload), created `tools/apply-preview-theme.py` to emit the preview palette JSON and apply live OSC terminal sequences + GTK 3/4 CSS + `dconf` color-scheme without `sudo`/`papirus-folders`, and wired `services/Wallpapers.qml` to run it during preview and `--restore` on cancel (`b5b667e2`, `5c695be6`).
- **Files touched:** `tools/apply-preview-theme.py`, `services/Colours.qml`, `services/Wallpapers.qml`, `docs/plans/017-live-system-theme-wallpaper-preview.md`, `docs/plans/018-fix-apply-preview-theme-import-path.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-014` | Plans: `017`, `018` | Commits: `b5b667e2`, `5c695be6`
- **Verification:** `python3 -m py_compile`, live `--wallpaper` / `--restore` smoke test, `./tools/check-gates.sh` (pass), `hyprctl reload` (`ok`), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates live terminal, GTK, Hyprland border, and shell theme updates while moving through `>wallpaper` with arrows (and clean restore on `Escape`).

## [T-013] 2026-12-08 — Launcher `>wallpaper` Left/Right Navigation & Reliable Live Theme Preview (`orion`)
- **Requested task:** Allow navigating the launcher `>wallpaper` carousel with Up/Left (previous) and Down/Right (next), and ensure the shell theme previews live as the user moves between wallpapers.
- **Solution summary:**
  - Added `Keys.onLeftPressed` (`decrementCurrentIndex`) and `Keys.onRightPressed` (`incrementCurrentIndex`) when `list.showWallpapers` is active in `modules/launcher/Content.qml`, passing cursor movement through normally in standard search mode (`aebb4349`).
  - Added 60 ms debouncing and single-flight queueing (`previewDebounce` + `previewColourQueued` + `onExited` relaunch) to `services/Wallpapers.qml`, removed the `Colours.scheme === "dynamic"` preview restriction, guarded `onStreamFinished` against stale post-close outputs, and reset `pendingPreviewClear` cleanly (`aebb4349`).
- **Files touched:** `modules/launcher/Content.qml`, `services/Wallpapers.qml`, `docs/plans/016-launcher-wallpaper-arrows-and-live-theme.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-013` | Plan: `016` | Commits: `aebb4349`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User tests `Super + Space` -> `>wallpaper`, navigates with Up/Left and Down/Right, and verifies live theme preview.

## [T-012] 2026-12-08 — Per-App System Tray Visibility Filter & Nexus Tray App Toggles (`orion`)
- **Requested task:** Let users choose individually which system tray apps are shown or hidden on the taskbar (including `Status.Passive` apps like Spotify) instead of globally showing all passive icons.
- **Solution summary:**
  - Added persisted `trayVisibleIds` (default `["spotify-client"]`), `trayHiddenIds`, `trayFilterRev`, `isTrayItemVisible()`, `setTrayItemVisible()`, `resetTrayFilters()`, and `orion` IPC handlers in `services/OrionConfig.qml`, and wired them into `modules/bar/components/Tray.qml` and `modules/bar/popouts/Content.qml` (`9d89b01c`).
  - Added an `Applications` section in `modules/nexus/pages/panels/taskbar/BarTray.qml` listing all running tray apps (Active and Passive) as per-app `ToggleRow` controls, an empty state card, and a `Reset app visibility` button (`a6d63311`).
- **Files touched:** `services/OrionConfig.qml`, `modules/bar/components/Tray.qml`, `modules/bar/popouts/Content.qml`, `modules/nexus/pages/panels/taskbar/BarTray.qml`, `docs/plans/014-tray-per-app-visibility-backend.md`, `docs/plans/015-nexus-tray-apps-toggles.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-012` | Plans: `014`, `015` | Commits: `9d89b01c`, `a6d63311`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), `caelestia shell orion getTrayFilters` (`{"visible":["spotify-client"],"hidden":[]}`).
- **Next step:** User validates Spotify icon + hover menu on the taskbar and per-app toggles in `Super + I` -> `Panels` -> `Taskbar` -> `Tray`.

## [T-011] 2026-12-08 — `logout` Exit Icon & Protect Underlying Windows From `Super+Q` / `Super+H` in Empty Drawer (`orion`)
- **Requested task:** Change the taskbar hidden-drawer exit button icon to an open-door exit arrow (`logout`), and prevent `Super+Q` from closing windows behind an empty hidden drawer.
- **Solution summary:**
  - Updated `exitHiddenBtn` in `modules/bar/Bar.qml` from `"close"` to `"logout"` (`dabdd2eb`).
  - Guarded `Super+Q` and `Super+H` in `~/.config/hypr/hyprland.lua` so when `mon.active_special_workspace` is open and the focused window does not belong to that special workspace, neither keybind closes or hides the underlying window behind the drawer.
- **Files touched:** `modules/bar/Bar.qml`, `docs/plans/013-hidden-drawer-logout-icon.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-011` | Plan: `013` | Commits: `dabdd2eb`
- **Verification:** `./tools/check-gates.sh` (pass), `luac -p` + `hyprctl reload` (`ok`, 0 errors), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates the `logout` icon and `Super+Q` safety inside an empty hidden drawer.

## [T-010] 2026-12-08 — Restrict Hidden Drawer Exit Strictly to Keyboard & Taskbar Exit Button (`orion`)
- **Requested task:** Prevent exiting the hidden drawer by clicking or scrolling on the workspace pill so exiting only happens via `Super+Shift+H` or the circular taskbar exit button.
- **Solution summary:**
  - Removed `MouseArea.onClicked` toggle calls in `modules/bar/components/workspaces/SpecialWorkspaces.qml` and replaced the wheel `toggle_special` dispatch in `modules/bar/Bar.qml::handleWheel` with an early `return` when a special workspace is active (`e95159a4`).
- **Files touched:** `modules/bar/components/workspaces/SpecialWorkspaces.qml`, `modules/bar/Bar.qml`, `docs/plans/012-disable-workspace-pill-exit-special.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-010` | Plan: `012` | Commits: `e95159a4`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User confirms clicking/scrolling the workspace pill no longer exits the hidden drawer, while `Super+Shift+H` and the circular exit button do.

## [T-009] 2026-12-08 — Per-Workspace Hidden Drawer (`Super+H` / `Super+Shift+H`) & Taskbar Exit Button (`orion`)
- **Requested task:** Bring Orion's per-workspace hidden drawer to Caelestia using `Super+H` (hide/unhide window) and `Super+Shift+H` (toggle drawer), disable opening special workspaces by clicking the active workspace pill, and show an exit button on the taskbar whenever a hidden drawer is open.
- **Solution summary:**
  - Added per-workspace hidden drawer bindings (`special:hidden-<ws_id>`) for `Super+H` (hide/unhide), `Super+Shift+H` (toggle), `hl.on("workspace.active", ...)` auto-close, and `dim_special = 0.35` in `~/.config/hypr/hyprland.lua`.
  - Added `Hypr.closeSpecial(screen)` in `services/Hypr.qml`, removed the workspace-click `Hypr.toggleSpecial("special")` trigger in `modules/bar/components/workspaces/Workspaces.qml`, fixed empty-click close in `modules/bar/components/workspaces/SpecialWorkspaces.qml` to close the actual active special workspace, and added a smoothly animated circular `close` exit button right under the workspaces pill in `modules/bar/Bar.qml` whenever a special workspace is active (`157b2fe1`).
- **Files touched:** `services/Hypr.qml`, `modules/bar/components/workspaces/Workspaces.qml`, `modules/bar/components/workspaces/SpecialWorkspaces.qml`, `modules/bar/Bar.qml`, `docs/plans/011-hidden-drawer-taskbar-exit.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-009` | Plan: `011` | Commits: `157b2fe1`
- **Verification:** `./tools/check-gates.sh` (pass), `luac -p` + `hyprctl reload` (`ok`, 0 errors), `caelestia shell -r -d` (`Configuration Loaded`, 0 warnings/errors).
- **Next step:** User validates `Super+H`, `Super+Shift+H`, workspace-bar click immunity, and the taskbar exit button live.

## [T-008] 2026-12-08 — One-Click Reset Buttons for Window Gaps and Opacity in Nexus (`orion`)
- **Requested task:** Add reset-to-default buttons for both tiling window gaps (`4 px / 8 px`) and shell translucency (`70% surface / 40% cards`) inside Nexus `Wallpaper & style`.
- **Solution summary:**
  - Added `defaultGapsIn` (`4`), `defaultGapsOut` (`8`), `hasCustomGaps`, and `resetGaps()` (+ `orion` IPC `resetGaps`) in `services/OrionConfig.qml`, plus a connected `Reset window gaps` `RowButton` in `modules/nexus/pages/WallpaperAndStyle.qml` (`72ca3605`).
  - Added a connected `Reset opacity` `RowButton` directly below the opacity sliders in `modules/nexus/pages/WallpaperAndStyle.qml` restoring `base = 0.7` / `layers = 0.4` (`0a0405be`).
- **Files touched:** `services/OrionConfig.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `docs/plans/009-reset-window-gaps.md`, `docs/plans/010-reset-transparency-defaults.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-008` | Plans: `009`, `010` | Commits: `72ca3605`, `0a0405be`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates both reset buttons in `Super + I` -> `Wallpaper & style`.

## [T-007] 2026-12-08 — Tighter Default Tiling Gaps & Live Nexus Window Layout Controls (`orion`)
- **Requested task:** Reduce default tiling gaps slightly and expose window spacing settings inside Nexus so they can be adjusted live.
- **Solution summary:**
  - Lowered default Hyprland gaps in `~/.config/hypr/hyprland.lua` and `services/OrionConfig.qml` from `6 / 12` to `4 / 8` (`gapsIn: 4`, `gapsOut: 8`).
  - Added persisted `gapsIn` (`0..32`) and `gapsOut` (`0..48`), live `applyHyprGaps()` (Lua + keyword fallback, re-applied on `Hypr.configReloaded`), and `orion` IPC `getGaps` / `setGaps` to `services/OrionConfig.qml` (`74408115`).
  - Added a `Window layout` section with `Window gap` and `Screen edge gap` `StepperRow` controls in `modules/nexus/pages/WallpaperAndStyle.qml` (`74408115`).
- **Files touched:** `services/OrionConfig.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `docs/plans/008-configurable-window-gaps.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-007` | Plan: `008` | Commits: `74408115`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), `caelestia shell orion getGaps` (`{"gapsIn":4,"gapsOut":8}`), `hyprctl getoption general:gaps_in` / `gaps_out` (`4` / `8`).
- **Next step:** User tests `Super + I` -> `Wallpaper & style` -> `Window layout` (`Window gap` / `Screen edge gap`) live.

## [T-006] 2026-12-08 — Disable Caps/Num Lock Toasts by Default & Expand Wallpaper Gallery (`orion`)
- **Requested task:** Disable popup toast notifications for Caps Lock and Num Lock (keeping taskbar indicators only) and add more wallpapers to the Wallpapers gallery.
- **Solution summary:**
  - Disabled `utilities.toasts.capsLockChanged` and `utilities.toasts.numLockChanged` in `~/.config/caelestia/shell.json` and seeded both to `false` on first-run initialization in `services/OrionConfig.qml` (`c0d2cff1`).
  - Generated and installed a curated collection of 16:9 glassmorphism-friendly wallpapers into `~/Pictures/Wallpapers/` (`orion-aurora.jpg`, `orion-obsidian.jpg`, `orion-sunset.jpg`, `orion-cyber.jpg`, `orion-nebula.jpg`, `orion-light-silk.jpg`, alongside `orion-vibrant.jpg`).
- **Files touched:** `services/OrionConfig.qml`, `docs/plans/007-disable-lock-key-toasts-default.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-006` | Plan: `007` | Commits: `c0d2cff1`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), `caelestia shell wallpapers list` confirmed all wallpapers indexed.
- **Next step:** User explores the new wallpapers in `Super + I` -> `Wallpaper & style` -> `Wallpapers` and confirms Caps/Num Lock no longer show toast popups.

## [T-005] 2026-12-08 — Fix Collapsed Menu Blocking Clicks on Controls Underneath (`orion`)
- **Requested task:** Fix the `Dark theme` switch in `Colours` not responding to direct clicks (only clicking the left side of the row worked).
- **Solution summary:**
  - Updated `components/controls/Menu.qml` to hide the collapsed menu overlay once faded (`visible: expanded || opacity > 0`) and bind its inner `MouseArea` `enabled`/`hoverEnabled` to `root.expanded` (`3759b1e5`).
- **Files touched:** `components/controls/Menu.qml`, `docs/plans/006-fix-collapsed-menu-mousearea.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Why / Future hooks:** Eliminates an upstream hit-testing bug across every `SelectRow` / `SplitButton` dropdown in Nexus where collapsed long menus silently swallowed clicks on the right side of the row underneath.
- **Traceability:** `docs/ai-trace.md#t-005` | Plan: `006` | Commits: `3759b1e5`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User verifies direct clicking on the `Dark theme` switch inside `Super + I` -> `Wallpaper & style` -> `Colours`.

## [T-004] 2026-12-08 — Default 70%/40% Opacity & Full Nexus Colours Page with Custom System Colour Overrides (`orion`)
- **Requested task:** Set default shell opacity to 70% surface / 40% cards and implement the placeholder `Wallpaper & style -> Colours` page in Nexus so the user can change base schemes and customize the recurring core system colours (primary accent, secondary, tertiary, surface/background, and text/icons) live.
- **Solution summary:**
  - Updated default translucency to `base: 0.7` (`70%`) and `layers: 0.4` (`40%`) in `~/.config/caelestia/shell.json` and seeded those defaults on first-run `orion.json` creation in `services/OrionConfig.qml` (`4297895a`).
  - Added persisted custom overrides (`customPrimary`, `customSecondary`, `customTertiary`, `customSurface`, `customOnSurface`), hex validation, reset, and `orion` IPC commands to `services/OrionConfig.qml`, plus live Material 3 harmonious token derivation (`applyCustomOverrides()`) and `setScheme(name)` in `services/Colours.qml` (`4297895a`).
  - Replaced the placeholder in `modules/nexus/pages/wallandstyle/ColourSelect.qml` with a full Nexus `Colours` page: built-in scheme selector (`Dynamic`, `Catppuccin`, `Dracula`, `Nord`, `Tokyo Night`, `Rose Pine`, `Gruvbox`, `Everforest`, `One Dark`, `Caelestia`, `Solarized`), Dark/Light toggle, live 5-pill palette preview, curated swatches + `#RRGGBB` hex inputs + per-role reset for all 5 system colour roles, and a global reset button (`3ed404d9`).
- **Files touched:** `services/OrionConfig.qml`, `services/Colours.qml`, `modules/nexus/pages/wallandstyle/ColourSelect.qml`, `docs/plans/004-orion-custom-colours-backend.md`, `docs/plans/005-nexus-colours-page.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Why / Future hooks:** Applying overrides directly onto `Colours.current` (restoring from `lastSchemeColours` before re-deriving) recolors every surface in the shell live via `Colours.palette` and `Colours.tPalette` without C++ rebuilds, and stays composable with any `caelestia scheme set` base palette.
- **Traceability:** `docs/ai-trace.md#t-004` | Plans: `004`, `005` | Commits: `4297895a`, `3ed404d9`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 warnings/errors), live IPC round-trip (`setCustomColour`/`resetCustomColours`) verified; Arch UI check pending user validation.
- **Next step:** User validates `Super + I` -> `Wallpaper & style` -> `Colours` live in Hyprland.

## [T-003] 2026-12-08 — High-Contrast Empty Notifications, Unrestricted 0–100% Opacity Sliders & Vibrant Wallpaper (`orion`)
- **Requested task:** Make `"All up to date!"` in the empty notifications sidebar clearly legible over translucent surfaces, remove artificial minimum opacity clamps on Nexus sliders, and set a vibrant colorful wallpaper to showcase translucency.
- **Solution summary:**
  - Updated `modules/sidebar/NotifDock.qml` so both the empty-state illustration `Colouriser` and `"All up to date!"` label use `Colours.palette.m3onSurface` instead of low-contrast `m3outlineVariant` (`0da0edf2`).
  - Removed the `0.2` / `0.1` minimum opacity clamps in `modules/nexus/pages/WallpaperAndStyle.qml` (`0%`–`100%` full user control) and aligned `services/Colours.qml::reloadHyprRules()` Lua `ignore_alpha` floor to `0` (`520243b3`).
  - Generated and applied a vibrant colorful glass-ribbon wallpaper at `~/Pictures/Wallpapers/orion-vibrant.jpg`.
- **Files touched:** `modules/sidebar/NotifDock.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `services/Colours.qml`, `docs/plans/002..003`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-003` | Plans: `002`, `003` | Commits: `0da0edf2`, `520243b3`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors).
- **Next step:** User validates contrast on `Super + N`, 0–100% opacity sliders in `Super + I`, and the vibrant wallpaper.

## [T-002] 2026-12-08 — Configurable Global Translucency Sliders in Nexus & Live Hyprland Blur (`orion`)
- **Requested task:** Add subtle translucency across the bar, launcher, drawers, and toasts, and make it configurable directly from Nexus.
- **Solution summary:**
  - Added two live `SliderRow` controls (`Surface opacity` -> `GlobalConfig.appearance.transparency.base`, `Card opacity` -> `GlobalConfig.appearance.transparency.layers`) directly below the `Transparency` toggle in `modules/nexus/pages/WallpaperAndStyle.qml` (`15207867`).
  - Updated `services/Colours.qml::reloadHyprRules()` to emit a valid named Hyprland 0.57.2 Lua `hl.layer_rule` (`name = "caelestia-drawers-blur"`) with dynamic `ignore_alpha` so Kawase blur updates in real time as the sliders move (`15207867`).
  - Switched `modules/utilities/toasts/ToastItem.qml` background colors to `Colours.tPalette.*` so system toasts share shell translucency (`15207867`).
  - Applied an initial frosted-glass preset (`base: 0.76, layers: 0.48`) in `~/.config/caelestia/shell.json` and lowered `ignore_alpha` to `0.15` in `~/.config/hypr/hyprland.lua`.
- **Files touched:** `modules/nexus/pages/WallpaperAndStyle.qml`, `services/Colours.qml`, `modules/utilities/toasts/ToastItem.qml`, `docs/plans/001-nexus-translucency-sliders-and-blur.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-002` | Plan: `docs/plans/001-nexus-translucency-sliders-and-blur.md` | Commits: `15207867`
- **Verification:** `./tools/check-gates.sh` (pass: 19 QML files), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), `hyprctl reload` (`ok`).
- **Next step:** User tests `Super + I` -> `Wallpaper & style` -> `Surface opacity` / `Card opacity` live sliders across bar, launcher, dashboard, and toasts.

## [T-001] 2026-12-08 — Fork Caelestia v2.5.0, Configurable Left/Right Bar Position & Compact Notifications/Toasts (`orion`)
- **Requested task:** Fork `caelestia-dots/shell` into `JarolRojas/orion-shell`, add a live Nexus setting to anchor the vertical bar on Left or Right (mirroring opposing side drawers cleanly), and make notifications and system toasts slightly more compact.
- **Solution summary:**
  - Created `services/OrionConfig.qml` (`barPosition` persisted in `~/.config/caelestia/orion.json` + IPC target `orion`) and added a native **Position (`Left` / `Right`)** `SelectRow` in `modules/nexus/pages/panels/TaskbarPanel.qml` (`f02f9777`).
  - Made `Exclusions.qml`, `BarWrapper.qml`, `ClipWrapper.qml`, `Panels.qml`, `ContentWindow.qml`, `Regions.qml`, `Interactions.qml`, and all side-drawer wrappers react dynamically to `OrionConfig.barOnRight`, replacing conditional `anchors.left`/`anchors.right` ternary pairs with atomic `x:` bindings so live Left <-> Right switching never stretches widths (`f02f9777`, `5d75cf2a`).
  - Compacted popup notifications (`84%` width, tight `notifsBg` width when sidebar is closed) and system toasts (`86%` width while preserving original rounded Material 3 proportions) (`f02f9777`, `5d75cf2a`, `864e21bc`, `31f269aa`).
- **Files touched:** `services/OrionConfig.qml`, `modules/nexus/pages/panels/TaskbarPanel.qml`, `modules/drawers/{Exclusions,Panels,ContentWindow,Regions,Interactions}.qml`, `modules/bar/{BarWrapper,popouts/ClipWrapper}.qml`, `modules/{osd,session,sidebar}/Wrapper.qml`, `modules/notifications/{Wrapper,Content,Notification}.qml`, `modules/utilities/toasts/{Toasts,ToastItem}.qml`.
- **Traceability:** `docs/ai-trace.md#t-001` | Commits: `f02f9777`, `5d75cf2a`, `864e21bc`, `31f269aa`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), live `reserved: 10 10 60 10` <-> `60 10 10 10` verified in Hyprland.
- **Next step:** Delegate all subsequent `orion-shell` features through `./tools/run-coder.sh` (DeepSeek/Kimi).
