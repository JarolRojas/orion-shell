# Plan 018: Fix `atomic_write` Import & `config_dir` Path in `apply-preview-theme.py`

## Root Cause
In `tools/apply-preview-theme.py`:
1. `atomic_write` lives in `caelestia.utils.paths` (not `caelestia.utils.file`, which does not exist).
2. `config_dir` is already `~/.config` (same as `caelestia/utils/theme.py`), so `config_dir / version / "gtk.css"` must be used instead of `config_dir.parent / version / "gtk.css"`.

## Scope (1 file)
1. `tools/apply-preview-theme.py`

## Exact Changes
- Replace `from caelestia.utils.file import atomic_write` + `from caelestia.utils.paths import config_dir, templates_dir` with `from caelestia.utils.paths import atomic_write, config_dir, templates_dir`.
- Replace `path = config_dir.parent / version / "gtk.css"` with `path = config_dir / version / "gtk.css"`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(tools): fix atomic_write import and gtk config path in preview helper`.
