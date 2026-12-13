# Plan 070 (Claude Escalation): Fix & Polish Organic Wallpaper Decomposition/Propagation Animation

## Original Task & Goal
When the user switches wallpapers (from Launcher, Nexus, Random, Upload) OR toggles ASCII wallpaper mode (`>ascii` in Launcher or Nexus toggle), the desktop wallpaper must play a striking, silky **organic digital decomposition / block-propagation animation** across the entire screen (so the ASCII or new wallpaper visibly propagates and decomposes across the background, never just popping in instantly).

## What Previous Attempts Tried (Commits + Gaps)
- `eaffefda` (Kimi, `[T-044]`): Added `tools/ascii-wallpaper.py`, `OrionConfig` persistence, and `Wallpapers.qml` cached ASCII generation (`Wallpapers.current` switches seamlessly between original and cached ASCII PNG). Works well.
- `a86b762c` (DeepSeek, `[T-044]`): Added horizontal `MultiEffect` wipe in `modules/background/Wallpaper.qml`, plus Nexus toggle and Launcher `>ascii` action. User wanted a cooler organic decomposition/propagation effect instead of a simple wipe.
- `cda8cbf4` (DeepSeek, `[T-045]`): Replaced horizontal wipe with `64x36` `Canvas` mask (`visible: false` child of `CachingImage`). User reported zero animation.
- `3c683c6e` (DeepSeek, `[T-046]`): Moved `Canvas` (`visible: true`) to sibling + `ShaderEffectSource { hideSource: true; live: true }` feeding `MultiEffect`. User STILL reported: *"sigue sin hacer ninguna animacion, simplemente aparece"*.

## Root Cause Diagnosis (Verified by Architect)
1. **Primary Bug (`modules/background/Wallpaper.qml` lines 28–36):**
   ```qml
   Component.onCompleted: {
       if (source)
           Qt.callLater(() => {
               current = imgComp.createObject(this, { path: source });
               completed = true;
           });
   }
   ```
   At shell startup, `Wallpapers.current` is initially `""` while `FileView` asynchronously reads `path.txt`. Because `if (source)` is `false` at `Component.onCompleted`, **`root.completed` NEVER becomes `true`!** Therefore, on every single wallpaper change afterward, `tryStart()` takes the `else` branch (`img.opacity = 1; slide.revealProgress = 1;`), completely skipping `anim.start()`!
2. **Secondary Risk to Verify (`MultiEffect` + `ShaderEffectSource` + `Canvas` in Qt6):**
   Verify carefully in `modules/background/Wallpaper.qml` that:
   - `ShaderEffectSource { visible: false; sourceItem: dissolveMask; hideSource: true; live: true }` actually renders and updates every frame into `MultiEffect { maskEnabled: true; maskSource: maskSrc }` in Qt 6.8/6.9 Wayland (note: in Qt6, `MultiEffect` `maskSource` requires a valid live texture and `ShaderEffectSource` with `visible: false` is fine ONLY if `live: true` and `dissolveMask` is actually repainted; alternatively `dissolveMask` with `layer.enabled: true` + `opacity: 0` or `ShaderEffectSource` with `visible: true; width: 0; height: 0` or `Canvas` `renderStrategy: Canvas.Threaded` / `Canvas.Immediate` should be verified).
   - Also check `onSourceChanged`: when `current` is created for the very first non-empty `source`, show it immediately (no startup flash) and set `completed = true`; on EVERY subsequent `source` change (including ASCII toggle, Nexus, Launcher, Random), play the full animation!
   - Guard against rapid consecutive wallpaper switches leaving stale `slide` instances behind (destroy older slides reliably once superseded).

## Required Fix (`modules/background/Wallpaper.qml` only, or `services/Wallpapers.qml` if needed)
1. Fix `root.completed` lifecycle in `modules/background/Wallpaper.qml` so the very first loaded wallpaper displays immediately and sets `completed = true`, and EVERY subsequent wallpaper/ASCII change triggers the decomposition/propagation animation.
2. Make the decomposition/propagation animation genuinely impressive, crisp, and 100% reliable in Qt6:
   - Crisp blocky digital cells (e.g., `64×36` or `80×45`) propagating organically across the screen (radial/multi-seed wave + per-cell noise jitter, with a visible translucent/glitching decomposition front so it feels like the wallpaper is breaking down into ASCII/digital blocks and spreading across the entire monitor over ~850–950 ms).
   - Zero idle GPU/CPU cost once `revealProgress === 1` (`layer.enabled: false` and `live: false` when finished).
   - Keep `scale: 1.0` so ASCII characters stay razor-sharp.
3. Also verify `modules/background/Visualiser.qml` / `DesktopClock.qml` aren't broken by `Wallpaper.qml`'s `current` property type.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY the modified source file(s) (never `docs/`).
- Commit with: `fix(wallpaper): fix completed lifecycle and organic block-propagation transition`
- Do NOT run `git push`.
