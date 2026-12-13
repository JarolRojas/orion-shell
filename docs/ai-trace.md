# Orion Shell AI Traceability & Technical Memory

Immutable reverse-chronological technical log linking every `[T-NNN]` task in `docs/DEVLOG.md`, exact Git commits, technical reasoning, and handoff notes for subsequent agents. Never delete historical entries or commit hashes.

## [T-060] 2026-12-13 — Independent System Audio & Microphone Toggles for Screen Recorder (`orion`) {#t-060}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-060]`) | **Plan:** `docs/plans/082-recorder-system-audio-and-mic-toggles.md`
- **Commits (immutable):** `7de83d2e` — `feat(recorder): add independent system audio and microphone toggles`
- **Execution:** `DeepSeek (attempt 2/4, deepseek-flash, 84s, 0 Claude tokens)` (attempt 1 hit 12-turn limit; attempt 2 finished gates and committed).
- **Technical reasoning & mental model:**
  - `caelestia record` only exposed `-s` (`default_output`) without microphone support; `tools/orion-record.sh` cleanly wraps `gpu-screen-recorder` with `-a "default_output|default_input"` (single mixed Opus track playable in all media players), `SIGINT` clean finalization, and `/dev/null` detachment.

## [T-059] 2026-12-13 — Fix Screen Recorder Dying After 3 Seconds Due to SIGPIPE (`orion`) {#t-059}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-059]`) | **Plan:** `docs/plans/081-fix-recorder-sigpipe.md`
- **Commits (immutable):** `ca7c938f` — `fix(recorder): redirect stdio to /dev/null so gpu-screen-recorder never dies from SIGPIPE`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 22s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/081-fix-recorder-sigpipe.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - `caelestia record` spawns `gpu-screen-recorder` with `start_new_session=True` without redirecting stdio, then exits after `proc.wait(1)`. `Quickshell.Io.Process` closes its stdout/stderr pipes on exit, so the first periodic `gsr info: update fps:` print (~3 s) killed `gpu-screen-recorder` with `SIGPIPE`. Redirecting stdio to `/dev/null` fixes it permanently.

## [T-058] 2026-12-13 — Auto-Detect GPU Vendor for VA-API Screen Recording Drivers in `install.sh` (`orion`) {#t-058}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-058]`) | **Plan:** `docs/plans/080-install-gpu-vaapi-autodetect.md`
- **Commits (immutable):** `2c283b84` — `feat(installer): auto-detect GPU vendor for VA-API screen recording drivers`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 33s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/080-install-gpu-vaapi-autodetect.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - Reading `/sys/class/drm/card*/device/vendor` directly requires zero extra tools (no `pciutils`/`lspci`), deduplicates multi-connector DRM nodes, and cleanly selects `intel-media-driver` on Intel/hybrid GPUs and `mesa` on AMD while staying safe in VMs/containers.

## [T-057] 2026-12-13 — Remove All Wheel/Scroll Handling from Nexus `SliderRow` (`orion`) {#t-057}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-057]`)
- **Commits (immutable):** `be44d37d` — `Revert "feat(nexus): allow horizontal-only scroll adjustment on SliderRow"`
- **Execution:** `agy` clean `git revert` (`5b6f8004`); preserved immutable history.
- **Technical reasoning & mental model:**
  - `modules/nexus/common/SliderRow.qml` now uses plain `StyledSlider` (click/drag only) with zero wheel/scroll handlers so scrolling Nexus pages never alters settings.

## [T-056] 2026-12-13 — Horizontal-Only Scroll Adjustment on Nexus `SliderRow` (`orion`) {#t-056}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-056]`) | **Plan:** `docs/plans/079-horizontal-scroll-on-nexus-sliders.md`
- **Commits (immutable):** `5b6f8004` — `feat(nexus): allow horizontal-only scroll adjustment on SliderRow`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 27s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/079-horizontal-scroll-on-nexus-sliders.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - `WheelHandler` inspects `|angleDelta.x| > |angleDelta.y|` before accepting, keeping vertical page scrolling 100% untouched while scaling horizontal deltas by `dx / 120` so touchpad two-finger horizontal swipes feel smooth and continuous.

## [T-055] 2026-12-13 — Disable Wheel Capture on Nexus `SliderRow` (`orion`) {#t-055}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-055]`) | **Plan:** `docs/plans/078-disable-slider-wheel-in-nexus.md`
- **Commits (immutable):** `9bcb9e01` — `fix(nexus): disable wheel adjustment on SliderRow so page scrolling never alters settings`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 22s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/078-disable-slider-wheel-in-nexus.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - `SliderRow` was the only Nexus setting row intercepting wheel events via `CustomMouseArea.onWheel`; removing that wrapper restores safe page scrolling across all Nexus pages.

## [T-054] 2026-12-13 — Organize Nexus Wallpaper & Style Page Into Clear Sections (`orion`) {#t-054}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-054]`) | **Plan:** `docs/plans/077-organize-nexus-wallpaper-style-page.md`
- **Commits (immutable):** `f78d42ef` — `style(nexus): organize wallpaper and style settings into clear sections`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 28s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/077-organize-nexus-wallpaper-style-page.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - Separating `Wallpaper`, `ASCII art`, `Appearance & glass`, and `Window layout` with `SectionHeader` + dynamic `first`/`last` `ConnectedRect` caps preserves clean card rounding regardless of conditional row visibility.

## [T-053] 2026-12-13 — ASCII Detail Level Slider (4 Levels) & Color/Monochrome Toggle in Nexus (`orion`) {#t-053}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-053]`) | **Plan:** `docs/plans/076-ascii-detail-and-color-controls.md`
- **Commits (immutable):** `ab15425f` — `feat(nexus): add ascii detail slider and color mode toggle`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 29s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/076-ascii-detail-and-color-controls.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - 4 density tiers (`low` 11×18, `medium` 8×14, `high` 6×10, `ultra` 4×7) map cleanly onto `SliderRow`'s normalized `0..1` range in 3 equal steps, and `Wallpapers.qml`'s existing `Connections` on `OrionConfig.onAsciiDensityChanged` / `onAsciiColorModeChanged` trigger cached regeneration and play the liquid ripple shader automatically.

## [T-052] 2026-12-13 — Top-Left to Bottom-Right Liquid Ripple & Nexus Transition Speed Slider (`orion`) {#t-052}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-052]`) | **Plan:** `docs/plans/075-diagonal-ripple-and-transition-slider.md`
- **Commits (immutable):**
  - `1e5f2b00` — `feat(wallpaper): expand liquid ripple top-left to bottom-right and add Nexus speed slider`
  - `ba2ea21e` — `build(wallpaper): recompile top-left to bottom-right liquid ripple qsb`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 34s, 0 Claude tokens)` for `.frag` + QML; `agy` compiled `.frag.qsb` atomically and reloaded shell.
- **Technical reasoning & mental model:**
  - Anchoring `delta = qt_TexCoord0 * vec2(1.7778, 1.0)` with `r = length(delta) / 2.04` starts the liquid wave cleanly at top-left `(0, 0)` and sweeps diagonally past bottom-right `(1, 1)` over `OrionConfig.wallpaperTransitionMs` (`2400 ms` default, `400..4400 ms` in Nexus).

## [T-051] 2026-12-13 — Slow Liquid Holographic Ripple Transition to 1750 ms (`orion`) {#t-051}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-051]`) | **Plan:** `docs/plans/074-slower-liquid-ripple-duration.md`
- **Commits (immutable):** `ced92312` — `style(wallpaper): slow liquid ripple transition to 1750ms`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 26s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/074-slower-liquid-ripple-duration.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - Extended `NumberAnimation.duration` from `1150 ms` to `1750 ms` (`Easing.OutCubic`) and kept the `70 ms` cleanup margin (`1820 ms`) so the old wallpaper never unmounts prematurely.

## [T-050] 2026-12-13 — Ultra-Fluid Liquid-Glass / Holographic Ripple Wallpaper Shader (`orion`) {#t-050}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-050]`) | **Plan:** `docs/plans/073-liquid-holographic-ripple-shader.md`
- **Commits (immutable):**
  - `f8090aad` — `feat(wallpaper): liquid holographic ripple shader transition`
  - `499c6e86` — `build(wallpaper): recompile liquid holographic ripple shader qsb`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 32s, 0 Claude tokens)` for `.frag` + QML; `agy` compiled `.frag.qsb` atomically and reloaded shell.
- **Technical reasoning & mental model:**
  - Continuous 3-octave FBM noise warping a balanced radial bloom eliminates all grid stair-stepping, while a Gaussian wavefront ribbon drives liquid-glass UV refraction (`0.016`), subtle chromatic aberration (`0.0045`), and Orion accent rim glow (`0.28`) before smoothly settling to pure sharp pixels.

## [T-049] 2026-12-13 — Smooth Monospace-Proportioned "ASCII Painting" Shader Transition (`orion`) {#t-049}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-049]`) | **Plan:** `docs/plans/072-smooth-ascii-paint-shader.md`
- **Commits (immutable):**
  - `bb41805e` — `feat(wallpaper): smooth ASCII painting shader transition`
  - `ef58ba0e` — `build(wallpaper): recompile smooth ascii paint shader qsb`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 29s, 0 Claude tokens)` for `.frag` + QML; `agy` compiled `.frag.qsb` atomically via `tmp -> mv` and reloaded shell.
- **Technical reasoning & mental model:**
  - Switching from `96x54` mosaic-quantized cells + hard `step()` flicker to `160x54` tall monospace character cells sampling crisp `qt_TexCoord0` with top-to-bottom `glyphFill` and `smoothstep` + `sin(f*pi)*(1-f)` phosphor glow creates a silky, organic "ASCII being painted" transition over `1350 ms` (`InOutSine`).

## [T-048] 2026-12-13 — GPU `ShaderEffect` (`.qsb`) Block-Decomposition Wallpaper Wave & WallItem Anchor Fix (`orion`) {#t-048}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-048]`) | **Plan:** `docs/plans/071-claude-gpu-shader-wallpaper-dissolve.md`
- **Commits (immutable):** `1626fb28` — `feat(wallpaper): replace canvas mask with GPU qsb ShaderEffect block-decomposition wave` (supersedes `9ce8bac0`, `3c683c6e`, `cda8cbf4`)
- **Execution:** `Claude Master (direct /claude request, sonnet, 54s)` wrote `.frag` + QML edits; `agy` compiled `.frag.qsb` via `/usr/lib/qt6/bin/qsb 6.12.1`, ran gates, committed `1626fb28`, and verified multi-frame live GPU propagation via 10-frame PPM capture.
- **Technical reasoning & mental model:**
  - `QQuickCanvasItem` in Qt 6 skips `onPaint()` when `visible: false`, so invisible `Canvas` masks never rendered intermediate frames. Replacing `Canvas` + `MultiEffect` with a compiled Qt 6.12 RHI `ShaderEffect` (`assets/shaders/wallpaper_dissolve.frag.qsb`) renders the `96x54` digital decomposition wave natively on the GPU at full refresh rate and disables `layer.enabled` once `revealProgress === 1`.
  - Note for future shader edits: always compile `.frag.qsb` BEFORE saving QML referencing it when `settings.watchFiles: true` is active in Quickshell, otherwise live auto-reload briefly attempts to load a missing `.qsb`.

## [T-047] 2026-12-13 — Fix Wallpaper `completed` Lifecycle & Multi-Seed Block-Propagation Dissolve (`orion`) {#t-047}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-047]`) | **Plan:** `docs/plans/070-claude-wallpaper-propagation-animation.md`
- **Commits (immutable):** `9ce8bac0` — `fix(wallpaper): fix completed lifecycle and organic block-propagation transition` (follows `cda8cbf4`, `3c683c6e`)
- **Execution:** `Claude Master (direct /claude request, sonnet, 75s)` via `./tools/run-coder.sh docs/plans/070-claude-wallpaper-propagation-animation.md --coder claude`.
- **Technical reasoning & mental model:**
  - `Wallpapers.current` is empty at `Wallpaper.qml` `Component.onCompleted` because `FileView` reads `path.txt` asynchronously; gating `completed = true` on `if (source)` left `completed === false` permanently, skipping `anim.start()` on every wallpaper change.
  - Passing `animate: current !== null` into `imgComp.createObject(...)` decouples transition triggering from startup timing, while `80x45` multi-seed (2–3 random origins) + jitter + flickering leading-edge `Canvas` mask (`layer.enabled: slide.masking`, `layer.smooth: false`) gives a crisp digital decomposition wave with zero idle layer cost.
- **Handoff notes for next AI:** If Qt6 ever skips painting an invisible layer-enabled `Canvas`, switch `dissolveMask` to `visible: true` behind a `ShaderEffectSource { hideSource: true; live: slide.masking }` or `Canvas.Immediate`.

## [T-046] 2026-12-13 — Fix Canvas Mask Rendering for Organic Block-Propagation Wallpaper Dissolve (`orion`) {#t-046}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-046]`) | **Plan:** `docs/plans/069-fix-canvas-mask-propagation.md`
- **Commits (immutable):** `3c683c6e` — `fix(wallpaper): render dissolve canvas via ShaderEffectSource sibling so block animation plays`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 33s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/069-fix-canvas-mask-propagation.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - Qt6 skips `Canvas.onPaint` when `visible: false`, and nesting `Canvas` inside a `layer.enabled` `Image` creates a circular texture dependency. Making `Canvas` (`visible: true`) a sibling of `CachingImage` and piping it through `ShaderEffectSource { hideSource: true; live: true; smooth: false }` into `MultiEffect.maskSource` fixes live painting cleanly.

## [T-045] 2026-12-13 — Organic Digital Block-Propagation Wallpaper Dissolve (`orion`) {#t-045}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-045]`) | **Plan:** `docs/plans/068-organic-block-dissolve-wallpaper-transition.md`
- **Commits (immutable):** `cda8cbf4` — `feat(wallpaper): add organic digital block-propagation dissolve transition`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 33s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/068-organic-block-dissolve-wallpaper-transition.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - A low-res `64x36` `Canvas` with `smooth: false` and `layer.smooth: false` upscaled by `MultiEffect` produces crisp, fast (~0.4 ms/frame) digital decomposition blocks across the full screen without custom GLSL shaders, and disables `layer.enabled` as soon as `revealProgress` reaches `1`.

## [T-044] 2026-12-13 — High-Detail TrueColor ASCII Wallpapers, Gradient-Dissolve Transition & Launcher/Nexus Controls (`orion`) {#t-044}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-044]`) | **Plans:** `docs/plans/066-ascii-wallpaper-engine.md`, `docs/plans/067-wallpaper-dissolve-and-ascii-ui.md`
- **Commits (immutable):**
  - `eaffefda` — `feat(wallpaper): add edge-aware ascii wallpaper generator and cached service`
  - `a86b762c` — `feat(wallpaper): add gradient dissolve transition and ascii controls in nexus and launcher`
- **Execution:** `Kimi (attempt 2/5, kimi-k3.1-pro)` for Plan 066; `DeepSeek (deepseek-flash)` for Plan 067 (committed `a86b762c`, gates verified green by `agy`, `0` Claude tokens).
- **Technical reasoning & mental model:**
  - Keeping `actualCurrent` as the original wallpaper path and exposing `current` as `(OrionConfig.asciiWallpaper && asciiCachePath ? asciiCachePath : actualCurrent)` guarantees toggling ASCII off instantly restores the original without duplicating files in `~/Pictures/Wallpapers/`.
  - `Wallpaper.qml` disables `layer.enabled` once `revealProgress === 1`, so the `MultiEffect` gradient-wipe mask only uses GPU memory during the ~750 ms transition and costs zero idle resources.

## [T-043] 2026-12-13 — Delete Local Wallpapers in Nexus & Remove Redundant Browse Button (`orion`) {#t-043}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-043]`) | **Plans:** `docs/plans/064-nexus-delete-wallpaper.md`, `docs/plans/065-remove-browse-wallpaper-button.md`
- **Commits (immutable):**
  - `c5bc5a4e` — `feat(nexus): allow deleting local wallpapers with two-click confirmation`
  - `0a61cd6d` — `refactor(nexus): remove browse wallpaper button and make upload primary`
- **Execution:** `DeepSeek (deepseek-flash)` — Plan 064 committed on attempt 1 (`c5bc5a4e`, `check-gates.sh` verified green by `agy` after stopping redundant retry), Plan 065 attempt 1/4 (`20s`), `0` Claude tokens.
- **Technical reasoning & mental model:**
  - `deleteWallpaper(path)` resolves `realpath` for both `Paths.wallsdir` and the target path before calling `rm -f`, preventing path traversal or deletion of `assets/wallpaper.webp`.
  - Inline 2-click confirmation on `WallItem` (`delete` -> `delete_forever` in `m3error` for 3 s, resetting on mouse leave) avoids accidental deletion without requiring a modal per tile.

## [T-042] 2026-12-13 — Upload Custom Wallpapers from Nexus (`orion`) {#t-042}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-042]`) | **Plan:** `docs/plans/063-nexus-upload-wallpaper.md`
- **Commits (immutable):** `85b22f8c` — `feat(nexus): add upload wallpaper button to import images into library`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 26s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/063-nexus-upload-wallpaper.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - Uses positional arguments in `sh -c` (`cp -- "$1" "$dest"`) to safely handle spaces/special characters in filenames without shell interpolation; `FileSystemModel` in `services/Wallpapers.qml` automatically picks up the copied file in `Paths.wallsdir`.

## [T-041] 2026-12-13 — Match Orion Glass Transparency & Card-Only Blur on Session ConfirmModal (`orion`) {#t-041}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-041]`) | **Plan:** `docs/plans/062-orion-glass-session-modal.md`
- **Commits (immutable):** `877cb5d7` — `style(session): match orion glass transparency and card-only blur on confirm modal`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 25s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/062-orion-glass-session-modal.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - Setting the fullscreen backdrop scrim alpha (`0.12`) strictly below Hyprland's `caelestia-blur` threshold (`ignore_alpha = 0.15`) keeps the desktop unblurred while letting Hyprland apply native Kawase blur exclusively to the translucent `Colours.tPalette.m3surface` modal card.

## [T-040] 2026-12-13 — Polish Session ConfirmModal, Disable Fullscreen Blur & Close on Arch Wiki (`orion`) {#t-040}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-040]`) | **Plans:** `docs/plans/059-polish-session-confirm-modal.md`, `docs/plans/060-close-modal-on-arch-wiki.md`, `docs/plans/061-fix-modal-badge-implicit-size.md`
- **Commits (immutable):**
  - `15350272` — `style(session): refine confirm modal design, remove fullscreen blur, and fix button overflow`
  - `5420ab4d` — `fix(session): close modal when opening arch wiki`
  - `a72bacdb` — `fix(session): set implicit badge size in layouts and add status chip icons`
- **Execution:** `DeepSeek (deepseek-flash)` — Plan 059 attempt 2/4 (attempt 1 hit 12-turn limit right before commit, attempt 2 verified gates and committed), Plan 060 attempt 1/4 (`19s`), Plan 061 attempt 1/4 (`25s`), `0` Claude tokens.
- **Technical reasoning & mental model:**
  - `caelestia-session-confirm` previously matched `^caelestia-.*$` (`blur = true, ignore_alpha = 0.15`), blurring the entire screen behind the scrim; an explicit `caelestia-session-confirm-noblur` rule restores a crisp desktop behind a light `0.36` dim.
  - Inside `ColumnLayout`/`RowLayout`, circular badge `StyledRect`s must declare `implicitWidth`/`implicitHeight` (not just `width`/`height`) so layouts reserve their space.

## [T-039] 2026-12-13 — Session Confirmation Modal & Hibernate Readiness Diagnostic (`orion`) {#t-039}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-039]`) | **Plans:** `docs/plans/057-session-confirm-and-hibernate-modal.md`, `docs/plans/058-fix-session-confirm-modal.md`
- **Commits (immutable):**
  - `42ddaff5` — `feat(session): add confirmation modal and hibernate readiness check`
  - `41d216bf` — `fix(session): import containers and fix confirm modal layout`
- **Execution:** `Kimi (attempt 1/5, kimi-k3.1-pro, 425s)` for Plan 057; `DeepSeek (attempt 1/4, deepseek-flash, 25s)` for Plan 058 follow-up fix (0 Claude tokens).
- **Technical reasoning & mental model:**
  - `qmllint` did not flag missing `qs.components.containers` because `StyledWindow` was unresolved; live reload caught `StyledWindow is not a type` immediately, and Plan 058 fixed the import, `MaterialIcon.fontStyle`, `Row` sibling verticalCenter anchor, and `RowLayout` footers.
  - Separating modal state + hibernate probe into `services/SessionModal.qml` keeps `ConfirmModal.qml` purely visual and prevents the side session drawer from staying open behind the centered overlay.

## [T-038] 2026-12-13 — Unfolding Hover Labels on Session Buttons (`orion`) {#t-038}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-038]`) | **Plan:** `docs/plans/056-session-button-hover-labels.md`
- **Commits (immutable):** `1e6a3f39` — `feat(session): add unfolding hover labels to session buttons`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 28s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/056-session-button-hover-labels.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - `sessionWrapper` only clips when `sidebar.visible`, so `labelPill` inside `SessionButton` renders cleanly outside the session column without altering `button.implicitWidth` or deforming `sessionBg`.
  - Using `x: OrionConfig.barOnRight ? button.width + gap : -width - gap` with animated `width` (`Anim.FastSpatial`) and `clip: true` smoothly unfolds the label away from the screen edge in both bar orientations while keeping zero dynamic `anchors.left`/`anchors.right` bindings.

## [T-037] 2026-12-13 — Hide Volume/Brightness OSD While Session Menu Is Open (`orion`) {#t-037}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-037]`) | **Plan:** `docs/plans/055-hide-osd-during-session.md`
- **Commits (immutable):** `933a137c` — `fix(osd): hide volume and brightness osd while session menu is open`
- **Execution:** `DeepSeek (attempt 1/4, deepseek-flash, 21s, 0 Claude tokens)` via `./tools/run-coder.sh docs/plans/055-hide-osd-during-session.md --coder deepseek-auto`.
- **Technical reasoning & mental model:**
  - `osdWrapper` is anchored adjacent to `sessionWrapper` on the same side edge, so hovering toward the session menu triggered `inDrawerSidePanel(panels.osdWrapper, x, y)` and slid out the volume/brightness OSD attached to the session panel.
  - Gating `shouldBeActive` in `modules/osd/Wrapper.qml` hides the OSD for all triggers while `session` is open, and gating `showOsd` in `modules/drawers/Interactions.qml` prevents `screenState.osd` from being latched `true` underneath while hovering the session menu.

## [T-036] 2026-12-13 — Clean Power-Key Session Menu via User `systemd-inhibit` & Debounced Toggle (`orion`) {#t-036}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-036]`) | **Plan:** `docs/plans/054-clean-power-key-session-menu.md`
- **Commits (immutable):** `63c7ce7a` — `feat(session): handle power key via user systemd-inhibit and debounced toggle`
- **Execution:** `deepseek-auto` (edited all 3 code files per Plan 054), audited & committed by `agy` after `./tools/check-gates.sh` and live reload/verification.
- **Technical reasoning & mental model:**
  - `systemd-inhibit --what=handle-power-key --mode=block` works unprivileged for the active desktop user via `polkit`/`logind`, avoiding `/etc/systemd/logind.conf.d/` drop-ins and `sudo` completely; if Orion Shell exits or crashes, the inhibitor is automatically released and default power-key handling resumes.
  - Some laptops expose both `Power Button` and `Intel HID 5 button array` input devices that can emit `KEY_POWER` (`XF86PowerOff`) almost simultaneously; `toggleDebounced(drawer)` with a 400 ms window prevents an immediate open-then-close flicker while still allowing a second deliberate press to close the menu.
  - `{ locked = true }` on `XF86PowerOff` matches Hyprland's `bindl` flag so the keybind works even when the lock screen is active.

## [T-035] 2026-12-13 — Clean Revert of Session Tooltips, Power Key & Collab Log (Keeping Super+T Fix) (`orion`) {#t-035}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-035]`)
- **Commits (immutable):** `3b0ffb0d` — `revert(session): remove session tooltips, power key bind, and logind drop-in`
- **Execution:** `agy` clean Git revert (`git checkout --` + `git revert --no-commit c415911f aafd4e8a` + `git rm docs/collab-log.md`; preserved full immutable history without reset/amend).
- **Technical reasoning & mental model:**
  - Verified `git diff 442d0b2f -- ':!docs/*'` leaves strictly the `in_path()` terminal lookup fix (`1e525ab6`) in `hypr/hyprland.lua`. `~/.config/foot/foot.ini` (`size=12`) was left untouched.

## [T-034] 2026-12-09 — Wallpaper Upload & Video Experiments (Reverted), Super+T Terminal Fix (`orion`) {#t-034}
- **Linked DEVLOG:** not added in this entry (see handoff notes) | **Plans:** `docs/plans/051-nexus-upload-wallpaper.md` (reverted), `docs/plans/052-video-wallpapers.md` (reverted), `docs/plans/053-hypr-terminal-detection-fix.md` (kept)
- **Commits (immutable):**
  - `ad2649db` — `feat(nexus): upload custom wallpapers into the library` (reverted by `ac56b892`)
  - `f1115e30` — `feat(wallpaper): support looping video wallpapers` (reverted by `56a0b3d1`)
  - `56a0b3d1` — `revert(wallpaper): undo video wallpaper support` (reverted by `64431456`)
  - `64431456` — `feat(wallpaper): re-enable looping video wallpapers` (reverted by `ac56b892`)
  - `ac56b892` — `revert(wallpaper): remove custom upload and video wallpaper support`
  - `1e525ab6` — `fix(hypr): detect terminal without os.execute` (kept)
- **Execution:** all by Claude (Haiku 5.5) directly in this session, with no agent delegation. No Kimi/DeepSeek tokens involved.
- **Net result:** wallpaper code is identical to `442d0b2f` (`git diff 442d0b2f HEAD -- . ':!hypr'` is empty). The only code change that remains is the Hyprland terminal fix.
- **Technical reasoning & mental model:**
  - `os.execute` does not work inside the Hyprland 0.57 Lua runtime (`nil, "No child processes", 10`). `pick_terminal()` therefore always fell back to `xterm`, which is not installed, so `SUPER + T` and `SUPER + Return` did nothing. The keybinds themselves were registered correctly. Use `io.open` on `PATH` entries instead.
  - Caelestia's `caelestia wallpaper -f` accepts only images (`is_valid_image` in the system CLI at `/usr/lib/python3.14/site-packages/caelestia/utils/wallpaper.py`). Video wallpapers therefore bypass the CLI and write `path.txt` directly, using an `ffmpeg` first frame for colours.
  - Importing `QtMultimedia` without `qt6-multimedia-ffmpeg` installed crashes quickshell while it loads QML (`QQmlThread` core dump). Install the package before touching any file that imports it.
  - `FileSystemModel.Filter` only has `NoFilter`, `Images`, `Files`, `Dirs`, so video discovery needs a second model with `Files` filtered in JS.
  - Video playback stutter is CPU-bound software decoding: AV1 3840x2160 60 fps uses ~400% CPU in quickshell, versus ~10% with a still image. Hardware decoding needs `intel-media-driver` (VAAPI for the Intel iGPU) and is not installed; the NVIDIA path needs `libcuda.so.1`, which is also missing. Qt honours `QT_FFMPEG_DECODING_HW_DEVICE_TYPES` (confirmed in the installed build).
- **Handoff notes for next AI:**
  - The DEVLOG entry for this work was not written (rule: do not read `docs/DEVLOG.md`). Add `[T-034]` there if the project wants parity with earlier tasks.
  - Only `docs/` changes are uncommitted (plans 051-053 and this entry). CLAUDE.md forbids staging `docs/`, so commit them only when the user asks.
  - `qt6-multimedia-ffmpeg` (installed by the user with `sudo`) is still on the system. Remove it with `sudo pacman -Rns qt6-multimedia-ffmpeg` if video support is abandoned.
  - Before re-enabling video, follow the prerequisites in plan 052 and verify quickshell CPU usage with `top -p $(pgrep -x qs)`.
  - Changes to `hypr/hyprland.lua` take effect with `hyprctl reload`; `hyprctl configerrors` must be empty.

## [T-032] 2026-12-09 — Self-Contained Repo: Bundled Hyprland Config, Wallpapers & Arch install.sh (`orion`) {#t-032}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-032]`) | **Plan:** `docs/plans/048-standalone-installer.md`
- **Commits (immutable):**
  - `3b580004` — `feat(hypr): bundle Hyprland Lua config and default Orion wallpapers`
  - `8aa3732e` — `feat(installer): add self-contained Arch Linux install.sh`
  - `26e1d72d` — `fix(installer): allow help before root privilege check`
- **Execution:** `3b580004` by agy directly (file moves/symlinks, no code logic). `install.sh`: DeepSeek attempts 1-4 hit `max_turns=12` (script wrote the file but never committed), then Kimi fallback attempt 1/3 committed both installer commits (0 Claude tokens).
- **Technical reasoning & mental model:**
  - `~/.config/hypr/*.lua` are now symlinks into `~/orion-shell/hypr/`, so `require("orion_snap")` still resolves via the Hyprland config dir while the source of truth lives in the repo.
  - `install.sh` skips the source plugin build when the AUR `caelestia-shell` package already provides it (override with `--rebuild`), and only ever removes symlinks that resolve inside the repo on `--uninstall`.

## [T-031] 2026-12-09 — Align Shortcut Clipboard Popout With Taskbar Button Position (`orion`) {#t-031}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-031]`) | **Plan:** `docs/plans/047-align-clipboard-shortcut-position.md`
- **Commits (immutable):** `82e27b9d` — `fix(clipboard): align shortcut popout position with taskbar button`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 32s, 0 Kimi / 0 Claude tokens)`.

## [T-030] 2026-12-09 — Fix ClipboardPopout Real Width (Item Root) & Compact Height (`orion`) {#t-030}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-030]`) | **Plan:** `docs/plans/046-fix-clipboard-popout-real-width-and-height.md`
- **Commits (immutable):** `e9b59efa` — `fix(clipboard): use Item root so popout width applies and reduce height`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 39s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - In Qt Quick Layouts, setting `implicitWidth` directly on a `ColumnLayout` is overridden by the layout's computed child width (~220px), which caused earlier width bumps (`420`, `540`) to have zero visual effect while list height grew. Using an `Item` root (`implicitWidth: 460`, `implicitHeight: layout.implicitHeight`) matches `AudioPopout.qml` and `ClockCalendar.qml` and enforces the true width.

## [T-029] 2026-12-09 — Fix Super+Shift+V Popout Outside Taskbar & Widen Clipboard Popout (`orion`) {#t-029}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-029]`) | **Plan:** `docs/plans/045-fix-clipboard-shortcut-and-widen-popout.md`
- **Commits (immutable):** `4c56f050` — `fix(clipboard): keep shortcut popout open outside taskbar and widen layout`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - `Interactions.qml` had two popout-closing paths: `onContainsMouseChanged` (already guarded in Plan 040) and `onPositionChanged` line 261 (which fired as soon as `HyprlandFocusGrab` delivered cursor position outside `inBarArea`/`popoutsWrapper`, immediately closing the popout unless the cursor was over the bar). Guarding line 261 with `!(popouts.currentName === "clipboard" && popouts.shortcutOpen)` resolves it cleanly.

## [T-028] 2026-12-09 — Enlarge Clipboard Popout Dimensions & Image Previews (`orion`) {#t-028}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-028]`) | **Plan:** `docs/plans/044-enlarge-clipboard-popout.md`
- **Commits (immutable):** `347e9f41` — `style(clipboard): enlarge popout dimensions and thumbnail previews`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 26s, 0 Kimi / 0 Claude tokens)`.

## [T-027] 2026-12-09 — Full Clipboard History Suite (Text + Images, Taskbar Icon, Popout, Super+Shift+V & Nexus Settings) (`orion`) {#t-027}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-027]`) | **Plans:** `docs/plans/038-clipboard-helper-and-config.md`, `docs/plans/039-clipboard-service-and-watchers.md`, `docs/plans/040-clipboard-popout-bar-and-shortcut.md`, `docs/plans/041-clipboard-popout-fix-and-nexus-settings.md`, `docs/plans/042-rename-clipboard-popout.md`, `docs/plans/043-fix-clipboard-scrollbar-flickable.md`
- **Commits (immutable):**
  - `40733e55` — `feat(clipboard): add cliphist helper and persisted clipboard settings`
  - `185fd6fd` — `feat(clipboard): add Clipboard service with live wl-paste watchers`
  - `b6743730` — `feat(clipboard): add taskbar icon, popout UI, and shortcut focus wiring`
  - `9b304cd0` — `feat(clipboard): fix popout item schema and add Nexus settings`
  - `f35d14fc` — `fix(clipboard): rename popout to ClipboardPopout to avoid singleton collision`
  - `362df19c` — `fix(clipboard): pass required flickable property to StyledScrollBar`
- **Execution:**
  - Plan 038: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 43s)`
  - Plan 039: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 39s)`
  - Plan 040: `Kimi (kimi-k3.1-pro, --coder auto, attempt 1/5, 264s)`
  - Plan 041: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 78s)` (attempt 1 hit `max_turns=12` after editing; attempt 2 verified gates and committed)
  - Plan 042: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 86s)` (attempt 1 hit `max_turns=12` mid-rename; attempt 2 finished clean `git mv` and committed)
  - Plan 043: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s)` (0 Claude tokens used across all 6 plans)
- **Technical reasoning & mental model:**
  - Managing `wl-paste --type text/image --watch` as Quickshell `Process` children inside `services/Clipboard.qml` guarantees clean lifecycle on reload and instant live reactivity whenever the user toggles history, image capture, or `maxItems` in Nexus without orphan daemons.
  - Naming collision caught on live reload: `modules/bar/popouts/Clipboard.qml` collided with `pragma Singleton` `services/Clipboard.qml` (`Composite Singleton Type Clipboard is not creatable`); renaming to `ClipboardPopout.qml` (matching `AudioPopout.qml`) resolved it cleanly.
  - Full UI audit of `b6743730` caught `item.type` vs `item.isImage`, missing `visible: active` on the image thumbnail `Loader`, and non-existent `Clipboard.paused`; live smoke test caught `StyledScrollBar`'s required `flickable` property — all resolved cleanly before handing to user.

## [T-026] 2026-12-09 — Reset Picker Selection on Region Switch & Icon Notification Actions With Tooltips (`orion`) {#t-026}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-026]`) | **Plans:** `docs/plans/036-reset-selection-on-mode-switch.md`, `docs/plans/037-notification-icon-actions-and-tooltips.md`
- **Commits (immutable):**
  - `a76764f6` — `fix(picker): reset selection when switching to region mode`
  - `14111809` — `feat(notifications): render icon actions with hover tooltips`
- **Execution:**
  - Plan 036: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s)`
  - Plan 037: `Kimi (kimi-k3.1-pro, fallback attempt 1/3 after 4 DeepSeek max_turns=12 timeouts, 0 Claude tokens)`
- **Attempt log (Plan 037):**
  - DeepSeek attempts 1–4: Applied edits accurately to `Notification.qml` and `screenshot-finish.sh` but hit `max_turns=12` before running the commit step.
  - Kimi fallback attempt 1/3: Verified diff against Plan 037, passed `./tools/check-gates.sh`, committed `14111809`.
- **Technical reasoning & mental model:**
  - Because `ButtonRow` (`plugin/src/Caelestia/Components/buttonrow.cpp`) lays out direct `ButtonBase` children and `Notification.qml` has no `clip: true` on `inner` or `actions`, rendering an inline Material 3 `ActionTooltip` (`m3inverseSurface` pill anchored above each button at `z: 50`, with `actions` at `z: 10`) avoids Wayland `PanelWindow` mask/overlay issues with QtQuick.Controls `ToolTip` while matching Orion's visual language.

## [T-025] 2026-12-09 — Fix Screenshot Unfreeze Blur, Clean Re-Freeze & High-Contrast Toolbar Selection (`orion`) {#t-025}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-025]`) | **Plan:** `docs/plans/035-picker-refreeze-and-toolbar-contrast.md`
- **Commits (immutable):** `b391c3c0` — `fix(picker): prevent overlay capture on refreeze and boost toolbar contrast`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 55s, 0 Kimi / 0 Claude tokens)`.
- **Attempt log:**
  - Attempt 1/4: Hit `max_turns=12` while reading and verifying tokens before committing.
  - Attempt 2/4: Completed all edits, passed `./tools/check-gates.sh`, committed `b391c3c0`.
- **Technical reasoning & mental model:**
  - Root cause of full-screen blur when turning Freeze off: `StyledWindow { name: "area-picker" }` uses Wayland namespace `caelestia-area-picker`, which matched Hyprland's generic `caelestia-blur` rule (`^caelestia-.*$`, `ignore_alpha = 0.15`). While frozen, `ScreencopyView` covered the window opaquely; once unfrozen, the `0.3` opacity tint triggered full-screen Kawase blur. Adding `caelestia-area-picker-noblur` (`blur = false`) keeps live screen mode razor-sharp.
  - `m3secondaryContainer` (`#2f3d4b`) was visually almost identical to `m3surfaceContainer` (`#161a1f`) in dark mode; switching `checked` buttons to `m3primary`/`m3onPrimary` and `Capture` to `m3tertiary`/`m3onTertiary` makes active selections unmistakable in both dark and light themes.

## [T-024] 2026-12-09 — macOS-Style Screenshot Suite, Fine-Tune Overlay, Auto Save+Clipboard & Utilities Card (`orion`) {#t-024}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-024]`) | **Plans:** `docs/plans/031-screenshot-finish-helper.md`, `docs/plans/032-macos-screenshot-toolbar-and-finetune.md`, `docs/plans/033-fix-picker-toolbar-button-props.md`, `docs/plans/034-utilities-screenshot-card.md`
- **Commits (immutable):**
  - `2563547b` — `feat(screenshot): add save, clipboard, and action notification helper`
  - `7a784688` — `feat(picker): add macOS-style toolbar and fine-tune selection`
  - `c675082e` — `fix(picker): add missing text prop and token fonts in toolbar`
  - `10b6ba5e` — `feat(utilities): add quick screenshot card`
- **Execution:**
  - Plan 031: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 25s)`
  - Plan 032: `Kimi (kimi-k3.1-pro, --coder auto, attempt 1/5)`
  - Plan 033: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 24s)`
  - Plan 034: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 37s)` (0 Claude tokens used across all 4 plans)
- **Technical reasoning & mental model:**
  - `agy`'s full-diff audit of `7a784688` caught a missing `property string text` declaration inside `component ToolbarButton: StyledRect` (which would have broken lazy QML loading at runtime) plus raw `font.pixelSize: 18` on `MaterialIcon`; resolved cleanly in `c675082e` before reloading.
  - Because `modules/utilities/Wrapper.qml` unloads `Content.qml` once the drawer slide-out finishes (`offsetScale === 1`), `Screenshot.qml` launches the picker via `Quickshell.execDetached(["sh", "-c", "sleep 0.28 && exec caelestia shell picker \"$1\"", "_", cmd])` instead of an in-tree QML `Timer`, guaranteeing the drawer finishes closing before `openFreeze` snapshots the screen without risking timer destruction.
  - Placing `Loader { id: screenshot }` at `z: 2` (above `record` at `z: 1`) prevents the `SplitButton` dropdown from rendering behind the Screen Recorder card.
- **Handoff notes for next AI:**
  - `swappy` is no longer forced on every capture; it is triggered on demand via the overlay toolbar `Edit` button (`E` key) or the notification's `Edit` action.
  - User requested Clipboard History (`cliphist` + `wl-paste` are already installed on Arch) as the next feature after verifying screenshots.

## [T-023] 2026-12-09 — Click Active Media App Button to Focus & Raise Window (`orion`) {#t-023}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-023]`) | **Plan:** `docs/plans/030-focus-active-media-player-window.md`
- **Commits (immutable):** `a3d25da0` — `feat(media): focus and raise active player window on SplitButton click`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 28s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - Wiring focus strictly on `SplitButton.stateLayer.onClicked` (rather than `MenuItem.onClicked`) ensures selecting another player from the dropdown only switches the active player without jumping windows or closing the dashboard, whereas clicking the active app button jumps straight to its window and brings it to top if floating.

## [T-022] 2026-12-09 — Set Duck GIF as Default Dashboard Mascot (`orion`) {#t-022}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-022]`) | **Plan:** `docs/plans/029-default-mascot-duck.md`
- **Commits (immutable):** `918e8f9a` — `feat(dashboard): set Duck GIF as default mascot`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s, 0 Kimi / 0 Claude tokens)`.

## [T-021] 2026-12-09 — Native 1.0x Mascot GIF Speed in Dashboard & Media (`orion`) {#t-021}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-021]`) | **Plan:** `docs/plans/028-natural-mascot-gif-speed.md`
- **Commits (immutable):** `115a1bd5` — `fix(dashboard): play mascot GIFs at native speed matching settings preview`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s, 0 Kimi / 0 Claude tokens)`.

## [T-020] 2026-12-09 — Replace Built-In Mascot GIFs With User-Downloaded Collection (`orion`) {#t-020}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-020]`) | **Plan:** `docs/plans/027-use-user-downloaded-mascot-gifs.md`
- **Commits (immutable):**
  - `96b0e2ef` — `feat(assets): replace mascot GIFs with user-selected collection`
  - `51c3fd25` — `feat(dashboard): update mascot presets to user-downloaded GIFs`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 24s, 0 Kimi / 0 Claude tokens)`.

## [T-019] 2026-12-09 — Configurable Dashboard Mascot GIFs & Media Lyrics/Mascot Toggle (`orion`) {#t-019}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-019]`) | **Plans:** `docs/plans/025-configurable-dashboard-mascot-gifs.md`, `docs/plans/026-mascot-presets-and-media-lyrics-toggle.md`
- **Commits (immutable):**
  - `d4fc7260` — `feat(assets): add predefined animated dashboard mascot GIFs`
  - `ad248979` — `feat(dashboard): make mascot GIF configurable with presets and custom files`
  - `4c8781aa` — `feat(assets): replace placeholder mascots with iconic music-dancing GIFs`
  - `33790bc8` — `feat(media): update mascot presets and add lyrics/mascot toggle`
- **Execution:** **0 Claude tokens used**:
  - Plan 025: `Kimi (kimi-k3.1-pro, --coder auto, attempt 2/5, 290s)` — attempt 1 hit `max_turns (12)`; attempt 2 fixed `builtinCard` ID reference, passed gates, and committed `ad248979`.
  - Plan 026: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 3/4, 82s)` — attempts 1–2 hit `max_turns (12)`; attempt 3 passed gates and committed `33790bc8`.
- **Technical reasoning & mental model:**
  - Active mascot path writes directly to native `GlobalConfig.paths.mediaGif` (persisted in `~/.config/caelestia/shell.json`), while `OrionConfig` stores the user's `customMediaGifs` library and `showMediaLyrics` preference in `~/.config/caelestia/orion.json`.
  - In `LyricsAndSelector.qml`, stacking `LyricList` and `AnimatedImage` (`visible: opacity > 0`) with `Behavior on opacity` gives a clean cross-fade without destroying `LyricList` state when toggling back and forth.

## [T-018] 2026-12-09 — Fix Lyrics Play/Pause Loading Deadlock & App Icons in Media Selector (`orion`) {#t-018}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-018]`) | **Plans:** `docs/plans/023-fix-lyrics-play-pause-stuck-loading.md`, `docs/plans/024-media-selector-app-icons.md`
- **Commits (immutable):**
  - `547fab87` — `fix(media): prevent lyrics reload deadlock on play/pause jitter`
  - `4a8e72fc` — `feat(media): display real application icons in dashboard player selector`
- **Execution:** **0 Claude tokens used**:
  - Plan 023: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s)`.
  - Plan 024: `Kimi (kimi-k3.1-pro, --coder auto, attempt 1/5, 70s)`.
- **Technical reasoning & mental model:**
  - In Caelestia's C++ `Lyrics::doLoad()`, calling `setTrack()` again for the same song (triggered by Spotify `p.length` jitter on Play/Pause) runs `setLoading(true)` + `clearLines()`, then `setSelectedCandidate(restored)` hits `if (m_selected == value) return;` and leaves `loading = true` forever. Deduplicating by normalized `artist\0title\0album` in `LyricList.qml` eliminates the re-entry completely without requiring a system C++ plugin rebuild.
  - Adding `imageIcon` onto `MenuItem` keeps all existing Material-icon menus/buttons untouched while allowing `SplitButton` and `Menu` to render crisp desktop app icons via `Quickshell.Widgets.IconImage`.

## [T-017] 2026-12-09 — Interactive Taskbar Clock Calendar Popout (`orion`) {#t-017}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-017]`) | **Plans:** `docs/plans/021-taskbar-clock-calendar-popout.md`, `docs/plans/022-fix-clock-calendar-font-builder.md`
- **Commits (immutable):**
  - `e114012b` — `feat(bar): add interactive calendar popout on clock hover`
  - `cf2e76a4` — `fix(bar): use font builder capitalization in ClockCalendar`
- **Execution:** **0 Claude tokens used**:
  - Plan 021: `Kimi (kimi-k3.1-pro, --coder auto, attempt 1/5, 91s)`.
  - Plan 022: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 24s)` — replaced duplicate `font:` + `font.capitalization:` with `Tokens.font.label.builders.medium.capitalisation(Font.Capitalize).build()`.
- **Technical reasoning & mental model:**
  - Wiring `"clock"` into `Bar.qml::checkPopout` and `popouts/Content.qml` automatically inherits Left/Right mirroring, morphing transitions, and hover persistence from `Wrapper.qml` + `Interactions.qml`.

## [T-016] 2026-12-09 — Full System Health Audit & Cold-Boot `Hypr.usingLua` Sync Fix (`orion`) {#t-016}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-016]`) | **Plan:** `docs/plans/020-sync-hypr-rules-on-using-lua-ready.md`
- **Commits (immutable):** `efe751b0` — `fix(hypr): re-apply saved gaps, blur, and borders when Hypr.usingLua initializes`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 15s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - `Hyprland.usingLua` initializes asynchronously after Quickshell queries Hyprland IPC; listening to `Hypr.onUsingLuaChanged` mirrors `services/Hypr.qml` itself (`onUsingLuaChanged: reloadDynamicConfs()`) and guarantees `applyHyprGaps()`, `reloadHyprRules()`, and `syncHyprBorders()` emit proper Lua `eval hl.*` calls on every cold boot.

## [T-015] 2026-12-09 — Fix Stale Hyprland Borders & Restore Race on Wallpaper Preview Cancel (`orion`) {#t-015}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-015]`) | **Plan:** `docs/plans/019-fix-preview-cancel-borders-and-restore-race.md`
- **Commits (immutable):** `9c444888` — `fix(launcher): restore borders and system theme cleanly on wallpaper preview cancel`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 21s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - In QML, `onShowPreviewChanged` runs synchronously before dependent `readonly property` bindings (`palette: showPreview ? preview : current`) re-evaluate; reading `root.showPreview ? root.preview : root.current` directly inside `syncHyprBorders()` eliminates the stale-border bug on cancel.
  - Deferring `--restore` to `getPreviewColoursProc.onExited` whenever `getPreviewColoursProc.running` is true eliminates the parallel-process race where an in-flight `--wallpaper` preview could finish after `--restore`.

## [T-014] 2026-12-09 — Full System Theme Live Preview During Launcher `>wallpaper` Navigation (`orion`) {#t-014}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-014]`) | **Plans:** `docs/plans/017-live-system-theme-wallpaper-preview.md`, `docs/plans/018-fix-apply-preview-theme-import-path.md`
- **Commits (immutable):**
  - `b5b667e2` — `feat(launcher): preview full system theme while browsing wallpapers`
  - `5c695be6` — `fix(tools): fix atomic_write import and gtk config path in preview helper`
- **Execution:** **0 Claude tokens used**:
  - Plan 017: `Kimi (kimi-k3.1-pro, --coder deepseek-auto fallback, attempt 2/3 after 4 DeepSeek max-turn failures, 411s)` — implemented `Colours.qml`, `Wallpapers.qml`, and `tools/apply-preview-theme.py` (`b5b667e2`).
  - Plan 018: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 18s)` — fixed `atomic_write` import (`caelestia.utils.paths`) and GTK path (`config_dir / version / "gtk.css"`) caught during `agy` live audit (`5c695be6`).
- **Technical reasoning & mental model:**
  - `caelestia wallpaper -p` only prints JSON for Quickshell's internal preview palette. `tools/apply-preview-theme.py` reuses `caelestia.utils.{wallpaper,theme,paths,scheme}` to print the exact same JSON first (`flush()`) and then immediately push OSC terminal sequences (`apply_terms`), GTK 3/4 CSS (`gtk.css`), and `dconf color-scheme` without mutating `scheme.json` or invoking `sudo papirus-folders`.
  - `Colours.syncHyprBorders()` updates Hyprland `general.col.{active,inactive}_border` live on every palette/preview/custom-colour change, so Hyprland borders stay in sync both during `>wallpaper` preview and Nexus `Colours` customization.

## [T-013] 2026-12-08 — Launcher `>wallpaper` Left/Right Navigation & Reliable Live Theme Preview (`orion`) {#t-013}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-013]`) | **Plan:** `docs/plans/016-launcher-wallpaper-arrows-and-live-theme.md`
- **Commits (immutable):** `aebb4349` — `feat(launcher): support left/right wallpaper navigation and live theme preview`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 26s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - Setting `getPreviewColoursProc.running = true` while a previous `caelestia wallpaper -p` process was still running was a silent no-op in Quickshell, dropping colour previews during arrow navigation.
  - A 60 ms `previewDebounce` timer plus a `previewColourQueued` flag checked in `onExited` guarantees the latest selected wallpaper always renders its live palette without spawning concurrent Python processes or leaking preview colours after `stopPreview()`.

## [T-012] 2026-12-08 — Per-App System Tray Visibility Filter & Nexus Tray App Toggles (`orion`) {#t-012}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-012]`) | **Plans:** `docs/plans/014-tray-per-app-visibility-backend.md`, `docs/plans/015-nexus-tray-apps-toggles.md`
- **Commits (immutable):**
  - `9d89b01c` — `feat(tray): add persisted per-app visibility filter for tray icons`
  - `a6d63311` — `feat(nexus): add per-app system tray visibility toggles`
- **Execution:** **0 Kimi / 0 Claude tokens used**:
  - Plan 014: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 29s)`.
  - Plan 015: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 68s)` — attempt 1 applied the edit and hit `max_turns (12)`; attempt 2 validated `./tools/check-gates.sh` and committed `a6d63311`.
- **Technical reasoning & mental model:**
  - Spotify on Linux registers its SNI tray item (`spotify-client`) with `Status.Passive`, which Caelestia's `Tray.qml` and `popouts/Content.qml` previously filtered out unconditionally.
  - Centralizing `isTrayItemVisible(item)` in `OrionConfig` with an integer `trayFilterRev` dependency keeps the taskbar icons, `trayItemsToIndices`, popout menus, and Nexus toggles strictly synchronized in real time.

## [T-011] 2026-12-08 — `logout` Exit Icon & Protect Underlying Windows From `Super+Q` / `Super+H` in Empty Drawer (`orion`) {#t-011}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-011]`) | **Plan:** `docs/plans/013-hidden-drawer-logout-icon.md`
- **Commits (immutable):** `dabdd2eb` — `style(bar): use logout icon on hidden drawer exit button`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 20s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - When an empty `special:hidden-<ws>` workspace is opened in Hyprland, keyboard focus stays on the last active window in the regular workspace underneath. Checking `drawer and drawer.name ~= "" and (not win.workspace or win.workspace.name ~= drawer.name)` in `hyprland.lua` prevents `Super+Q` from killing (and `Super+H` from silently hiding) windows behind the dimmed glass.

## [T-010] 2026-12-08 — Restrict Hidden Drawer Exit Strictly to Keyboard & Taskbar Exit Button (`orion`) {#t-010}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-010]`) | **Plan:** `docs/plans/012-disable-workspace-pill-exit-special.md`
- **Commits (immutable):** `e95159a4` — `fix(bar): prevent exiting hidden drawer via workspace pill`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 15s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - Removing `onClicked` in `SpecialWorkspaces.qml` and early-returning in `Bar.qml::handleWheel` when `specialWs` is active ensures the workspace pill neither enters nor exits hidden drawers; only `Super+Shift+H` and `exitHiddenBtn` control drawer exit.

## [T-009] 2026-12-08 — Per-Workspace Hidden Drawer (`Super+H` / `Super+Shift+H`) & Taskbar Exit Button (`orion`) {#t-009}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-009]`) | **Plan:** `docs/plans/011-hidden-drawer-taskbar-exit.md`
- **Commits (immutable):** `157b2fe1` — `feat(bar): disable workspace-click special toggle and add hidden drawer exit button`
- **Execution:** `Kimi (kimi-k3.1-pro, --coder deepseek-auto fallback, attempt 1/3 after 4 DeepSeek max-turn failures, 234s total, 0 Claude tokens)` — DeepSeek applied all 4 file edits and hit `max_turns (12)`; Kimi validated `./tools/check-gates.sh` and committed `157b2fe1`.
- **Technical reasoning & mental model:**
  - `Workspaces.qml` previously toggled `special:special` when clicking the already-active workspace dot; removing that branch guarantees the hidden drawer can only be entered via `Super+Shift+H`.
  - Wrapping `Workspaces` and `exitHiddenBtn` inside a `ColumnLayout` in `Bar.qml`'s `workspaces` `DelegateChoice` keeps the exit button anchored directly beneath the workspace pill regardless of bar entry order, while collapsing to `0px` height (`spacing: 0`) when no special workspace is active.

## [T-008] 2026-12-08 — One-Click Reset Buttons for Window Gaps and Opacity in Nexus (`orion`) {#t-008}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-008]`) | **Plans:** `docs/plans/009-reset-window-gaps.md`, `docs/plans/010-reset-transparency-defaults.md`
- **Commits (immutable):**
  - `72ca3605` — `feat(layout): add reset button for window gaps in Nexus`
  - `0a0405be` — `feat(appearance): add reset opacity button in Nexus`
- **Execution:** **0 Claude tokens used**:
  - Plan 009: DeepSeek committed `72ca3605` on attempt 1, then hit `max_turns` because `docs/plans/010-reset-transparency-defaults.md` was created untracked before the run finished; Kimi fallback attempt 1/3 confirmed gates pass and exited 0.
  - Plan 010: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 24s)`.
- **Technical reasoning & mental model:**
  - Rounding `transparency.{base,layers} * 100` avoids IEEE-754 float drift when computing `disabled` state on `Reset opacity`.
  - Operational note for `agy`: never write a subsequent `docs/plans/NNN.md` while `./tools/run-coder.sh` is running, since `git status --porcelain` sees the untracked plan file and triggers retries.

## [T-007] 2026-12-08 — Tighter Default Tiling Gaps & Live Nexus Window Layout Controls (`orion`) {#t-007}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-007]`) | **Plan:** `docs/plans/008-configurable-window-gaps.md`
- **Commits (immutable):** `74408115` — `feat(layout): add configurable tiling window gaps in Nexus`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 57s, 0 Kimi / 0 Claude tokens)` — attempt 1 applied both file edits and hit `max_turns (12)`; attempt 2 validated `./tools/check-gates.sh` and committed `74408115`.
- **Technical reasoning & mental model:**
  - Hyprland 0.57.2 Lua supports live gap updates via `eval hl.config({ general = { gaps_in = N, gaps_out = M } })` through `Hypr.extras.batchMessage`. Listening to `Hypr.onConfigReloaded` ensures saved Orion gaps survive manual `hyprctl reload`.
  - Placing `Window gap` (`gapsIn`) and `Screen edge gap` (`gapsOut`) as `StepperRow` items under `Window layout` in `WallpaperAndStyle.qml` matches the native Nexus appearance flow.

## [T-006] 2026-12-08 — Disable Caps/Num Lock Toasts by Default & Expand Wallpaper Gallery (`orion`) {#t-006}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-006]`) | **Plan:** `docs/plans/007-disable-lock-key-toasts-default.md`
- **Commits (immutable):** `c0d2cff1` — `feat(config): disable caps and num lock toasts by default`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 13s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - Caelestia natively exposes `GlobalConfig.utilities.toasts.{capsLockChanged,numLockChanged}` (backed by `~/.config/caelestia/shell.json` and editable in Nexus -> `Services` -> `Notifications`). Setting both to `false` silences the popup toasts without affecting the taskbar `LockStatus.qml` icons.
  - Seeding both inside `OrionConfig.qml`'s `FileViewError.FileNotFound` branch preserves user overrides while giving fresh installs the cleaner default.

## [T-005] 2026-12-08 — Fix Collapsed Menu Blocking Clicks on Controls Underneath (`orion`) {#t-005}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-005]`) | **Plan:** `docs/plans/006-fix-collapsed-menu-mousearea.md`
- **Commits (immutable):** `3759b1e5` — `fix(controls): disable hit testing on collapsed menu overlay`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 13s, 0 Kimi / 0 Claude tokens)`.
- **Technical reasoning & mental model:**
  - `components/controls/Menu.qml` kept its inner `Elevation` `MouseArea` `enabled: true` even when collapsed (`opacity: 0`, `yScale: 0.1`). For an 11-item dropdown like `Colour scheme`, the invisible ~`200x45px` rectangle sat directly over the right-aligned `Dark theme` switch immediately below it.
  - Adding `visible: expanded || opacity > 0` on root and `enabled: root.expanded` + `hoverEnabled: root.expanded` on the inner `MouseArea` preserves the fade-out animation while immediately releasing hit-testing on close.

## [T-004] 2026-12-08 — Default 70%/40% Opacity & Full Nexus Colours Page with Custom System Colour Overrides (`orion`) {#t-004}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-004]`) | **Plans:** `docs/plans/004-orion-custom-colours-backend.md`, `docs/plans/005-nexus-colours-page.md`
- **Commits (immutable):**
  - `4297895a` — `feat(colours): add persisted custom system colour overrides`
  - `3ed404d9` — `feat(nexus): implement Colours page with schemes and custom colour overrides`
- **Execution:** **0 Claude tokens used**:
  - Plan 004: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 99s)` — attempt 1 finished `OrionConfig.qml` and hit `max_turns (12)`; attempt 2 completed `Colours.qml`, passed `./tools/check-gates.sh`, and committed `4297895a`.
  - Plan 005: `Kimi (kimi-k3.1-pro, --coder deepseek-auto fallback, attempt 1/3 after 4 DeepSeek max-turn failures, 267s total)` — DeepSeek hit `max_turns (12)` across 4 attempts while editing/validating `ColourSelect.qml`; Kimi finished validation cleanly and committed `3ed404d9`.
- **Technical reasoning & mental model:**
  - `Colours.current` is the single source of truth feeding both `Colours.palette` and translucent `Colours.tPalette`. Snapshotting `lastSchemeColours` on `load(..., false)` lets `applyCustomOverrides()` cleanly restore base tokens whenever any single role is cleared or reset, without reloading `scheme.json`.
  - String-to-color coercion in `Colours.qml` assigns hex strings onto typed `color` properties (`current.m3primary = hex; const c = current.m3primary`) instead of non-standard `Qt.color()`, and `tone()` guards achromatic colors (`hslHue < 0`) so pure white/gray/black never produce NaN or hue artifacts.
  - `ColourSelect.qml` uses `StyledTextField.Filled` (avoiding an upstream `root.Tokens` bug in `StyledTextField.Outlined` placeholder state) and `SelectRow` with `list<MenuItem>.find(...)` matching `LanguageAndRegion.qml`.
- **Handoff notes for next AI:**
  - `OrionConfig` IPC target `orion` now exposes `getCustomColours()`, `setCustomColour(role, hex)`, and `resetCustomColours()` for quick scripted verification.
  - If users ask for an interactive full-spectrum color wheel/HSV picker later, it can slot directly into `ColourRoleRow` inside `modules/nexus/pages/wallandstyle/ColourSelect.qml` without touching the backend.

## [T-003] 2026-12-08 — High-Contrast Empty Notifications, Unrestricted 0–100% Opacity Sliders & Vibrant Wallpaper (`orion`) {#t-003}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-003]`) | **Plans:** `docs/plans/002-fix-empty-notif-contrast.md`, `docs/plans/003-allow-zero-min-opacity-sliders.md`
- **Commits (immutable):**
  - `0da0edf2` — `fix(sidebar): increase empty notifications contrast for translucent backgrounds`
  - `520243b3` — `feat(appearance): allow 0-100% range on Nexus opacity sliders`
- **Execution:** **0 Kimi / 0 Claude tokens used**:
  - Plan 002: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 20s)`.
  - Plan 003: `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 1/4, 20s)`.
- **Technical reasoning & mental model:**
  - `m3outlineVariant` fades into the background under translucent glass; switching both the empty-state illustration and label to `m3onSurface` keeps crisp white contrast in dark mode and dark contrast in light mode.
  - Allowing `0..1` (`0%`–`100%`) on both `Surface opacity` and `Card opacity` puts full aesthetic control in the user's hands, with `ignore_alpha` clamped at `>= 0`.

## [T-002] 2026-12-08 — Configurable Global Translucency Sliders in Nexus & Live Hyprland Blur (`orion`) {#t-002}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-002]`) | **Plan:** `docs/plans/001-nexus-translucency-sliders-and-blur.md`
- **Commits (immutable):** `15207867` — `feat(appearance): add Nexus translucency sliders and live Hyprland blur`
- **Execution:** `DeepSeek (deepseek-flash, --coder deepseek-auto, attempt 2/4, 61s, 0 Kimi / 0 Claude tokens)` — attempt 1 applied all edits and hit `max_turns (12)`; attempt 2 verified `./tools/check-gates.sh` and committed `15207867`.
- **Technical reasoning & mental model:**
  - Caelestia already computes translucent `Colours.tPalette.*` from `GlobalConfig.appearance.transparency.{enabled,base,layers}`, but Nexus only exposed the boolean toggle (leaving `base` stuck at opaque `0.85`). Adding two `SliderRow` controls wired directly to `GlobalConfig.appearance.transparency.{base,layers}` unlocks real-time glassmorphism tuning across bar, launcher, dashboard, popouts, sidebar, OSD, notifications, and toasts.
  - Hyprland 0.57.2 Lua `hl.layer_rule` requires a `name` field; emitting a single named `caelestia-drawers-blur` rule keeps live Kawase blur synced with `transparency.base`.
- **Handoff notes for next AI:**
  - `GlobalConfig.appearance.transparency` writes directly to `~/.config/caelestia/shell.json`; no `OrionConfig.qml` duplication is needed for translucency.

## [T-001] 2026-12-08 — Fork Caelestia v2.5.0, Configurable Left/Right Bar Position & Compact Notifications/Toasts (`orion`) {#t-001}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-001]`)
- **Commits (immutable):**
  - `f02f9777` — `feat(bar): make left/right bar position configurable and compact notifications`
  - `5d75cf2a` — `fix(bar): use atomic x bindings for live switching and tighten notification group width`
  - `864e21bc` — `style(toasts): make system toast popups more compact`
  - `31f269aa` — `fix(toasts): preserve rounded toast design and fix notification top padding`
- **Execution:** Direct bootstrap by `agy` prior to installing `tools/run-coder.sh` in `orion-shell`. All future coding tasks must delegate via `./tools/run-coder.sh`.
- **Technical reasoning & mental model:**
  - Branched `orion` from `origin/stable` (`v2.5.0`, `d999d487`) to match the system-installed `/usr/lib/qt6/qml/Caelestia` Qt6 plugin ABI; `~/.config/quickshell/caelestia` symlinks to `~/orion-shell` for live hot-reload.
  - Conditional `anchors.left`/`anchors.right` ternary pairs evaluate sequentially in Qt Quick, briefly activating both anchors and stretching item width to parent width; atomic `x:` bindings completely eliminate the bug and are now enforced by `./tools/check-gates.sh`.
  - `modules/notifications/Wrapper.qml` originally used `Math.max(sidebarPanel.width, content.implicitWidth)` unconditionally; gating it on `sidebarPanel.visible` ensures `notifsBg` hugs compact notifications when the sidebar is closed.
  - `ToastItem.qml` must keep `Tokens.rounding.large` and `Tokens.font.icon.builders.large.scale(...)` (`.normal` does not exist on `icon.builders`).
- **Handoff notes for next AI:**
  - Use `OrionConfig.qml` (`~/.config/caelestia/orion.json`) for new fork settings so no C++ plugin rebuild is needed.
  - Run `./tools/check-gates.sh` before every commit and never push without explicit user permission.
