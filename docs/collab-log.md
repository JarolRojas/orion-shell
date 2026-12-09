# Collaboration Log (Claude / Kimi / DeepSeek / agy)

Shared working log for every model that touches this repository. Any model may pick up work where another
stopped, so this file is the source of truth for recent changes. Read it first, append to it after every
task. Never delete or rewrite earlier entries; add corrections as new entries.

## Authority of this file

The user explicitly authorised, for this collaboration:
- Reading `docs/DEVLOG.md`, `docs/ai-trace.md` and `docs/collab-log.md`.
- Staging and committing files under `docs/` that you wrote or changed in this collaboration.

The rest of `CLAUDE.md` still applies: no silent `sudo`, no secrets in code or logs, no `git push`, no
`git commit --amend`, no reset/squash/delete of existing commits, zero emojis, English identifiers and
commits, GPL-3.0 preserved.

## Project context (read once per new session)

- **Orion Shell** is a fork of Caelestia v2.5.0 (GPL-3.0): a Quickshell / Qt6 QML desktop shell on
  **Hyprland 0.57** (Lua config). Caelestia's Python CLI (`caelestia`) and C++ models come from the system
  package under `/usr/lib`; this repo holds the QML shell, `hypr/` (Lua config, symlinked from
  `~/.config/hypr/`), `install.sh` (Arch installer), `tools/` and `docs/`.
- **Nexus** is the settings UI (`modules/nexus/`). Wallpaper settings live in
  `modules/nexus/pages/WallpaperAndStyle.qml` and `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`.
- **Wallpapers** are served by `services/Wallpapers.qml` (images only; `Paths.wallsdir`, usually
  `~/Pictures/Wallpapers`). The background renders in `modules/background/Wallpaper.qml`.
- **Orion settings** persist in `services/OrionConfig.qml` (`~/.config/caelestia/orion.json`) so they work
  without rebuilding the Caelestia plugin.
- **Terminal:** `foot` is the default (plan 050). `hypr/hyprland.lua` picks the first installed terminal
  from `foot, ghostty, kitty, alacritty, wezterm, konsole, gnome-terminal, xterm`.
- **Plans** live in `docs/plans/NNN-*.md` (latest: 053). **Traceability** lives in `docs/ai-trace.md` (latest:
  T-034) and `docs/DEVLOG.md` (latest: T-034).
- **Gates:** `./tools/check-gates.sh` must exit 0 before every commit.
- **Local environment facts:** `os.execute` does NOT work inside the Hyprland Lua runtime (use `io.open`
  on `PATH`). `QtMultimedia` needs `qt6-multimedia-ffmpeg`, otherwise quickshell crashes while loading QML.
  The machine is a laptop with an Intel Iris Xe iGPU and an NVIDIA RTX 3060.

## Rules for every model

1. Read this file before changing anything. Read the latest plan or entry you need, not the whole repo.
2. Do not scan the repo recursively (`find`, `ls -R`, `tree`) unless the user asks.
3. Write small, verifiable changes. Run `./tools/check-gates.sh` before each commit.
4. Stage only the files you changed. Use `git add <file>`, never `git add -A`.
5. Commit with Conventional Commits in English: `feat(scope): ...`, `fix(scope): ...`, `docs(scope): ...`,
   `revert(scope): ...`. Never amend, squash, reset or delete existing commits. Never push.
6. End every commit message with: `Co-Authored-By: <your model name> <noreply@anthropic.com>`
   (use your real model name in that line).
7. Append an entry to the **Log** section below for every task, with the exact template given there.
8. Report back to the user in Spanish: what changed, why, what is still pending, and which commits.

## Log (newest first)

Entry template:

```
### [C-NNN] YYYY-MM-DD — Short title
- **Model:** name and version (e.g. Kimi kimi-k3.1-pro via orion-cc)
- **Request:** what the user asked, in one or two sentences.
- **Changes:** files touched, one bullet each, with the reason.
- **Commits:** hash — message (or "none").
- **Verification:** commands run and their results. Say explicitly what was NOT verified.
- **Open items / next step:** what the next model or agy should do first.
- **Assumptions:** anything you decided without asking.
```

### [C-001] 2026-12-10 — Shared collaboration log created

- **Model:** Claude (Haiku 5.5)
- **Request:** Create one shared file where Claude, Kimi and DeepSeek record all work, so any model (and agy later) can continue with full context.
- **Changes:**
  - `docs/collab-log.md`: this file, with project context, rules and the log template.
- **Commits:** pending (see user request for commits in this collaboration).
- **Verification:** file created; no code changed.
- **Open items / next step:**
  1. Confirm the model names used by `orion-cc`. Claude Code printed `Model "kimi-k3.1-pro" isn't recognized` and `Model "deepseek-flash" isn't recognized` (context assumed to be 1M tokens). The chat still answered "hola", so the endpoint accepts requests, but verify the exact names in the provider docs (`DEEPSEEK_MODEL` in `~/.config/orion/deepseek.env`, `KIMI_MODEL` in `~/.config/orion/kimi.env`).
  2. Verify that Super+T opens `foot` with a real key press (fix in `1e525ab6`, plan 053).
  3. Video wallpapers are reverted (plan 052). Re-enable only after installing `intel-media-driver` and verifying CPU use.
  4. Consider reading `docs/ai-trace.md` and `docs/DEVLOG.md` only for the entries you need, not whole.
- **Assumptions:** this file is the new shared log; `docs/ai-trace.md` and `docs/DEVLOG.md` stay as they are and are still updated by agy-style tasks.
