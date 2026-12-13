# Plan 080: Auto-Detect GPU Vendor for VA-API Recording Drivers in install.sh

## Goal
Update `install.sh` so hardware video encoding drivers for `gpu-screen-recorder` are installed automatically based on the user's detected GPU vendor (avoiding installing Intel drivers on non-Intel systems).

## File to Edit (1 file only)

1. `install.sh`
   - Add a small helper `detect_gpu_video_packages()` right above `install_deps()`:
     - Loops over `/sys/class/drm/card*/device/vendor` (with `shopt -s nullglob` or `[ -r "$f" ]` guard so missing DRM nodes in VMs/containers never fail).
     - Tracks unique vendors:
       - If `0x8086` (Intel) is detected -> echo `intel-media-driver`.
       - If `0x1002` (AMD) is detected -> echo `mesa`.
       - NVIDIA (`0x10de`) uses NVENC via `nvidia-utils` already configured by the user, so add nothing extra.
   - In `install_deps()`:
     - Capture detected packages into a local array `gpu_pkgs=()` via `mapfile -t gpu_pkgs < <(detect_gpu_video_packages)` (or `read` loop).
     - Pass `"${gpu_pkgs[@]}"` along with the existing official packages to `install_official_packages` (or call `install_official_packages "${gpu_pkgs[@]}"` when `${#gpu_pkgs[@]} -gt 0` with an `info` message).

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0, including `bash -n`).
- Stage ONLY `install.sh`.
- Commit with: `feat(installer): auto-detect GPU vendor for VA-API screen recording drivers`
- Do NOT edit `docs/` and do NOT run `git push`.
