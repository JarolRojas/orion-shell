# Plan 006: Prevent Collapsed Menu From Swallowing Clicks Underneath

## Root Cause
In `components/controls/Menu.qml`, when `expanded` is `false`, `root` only sets `opacity: 0` (and `menu` scales `yScale: 0.1`), while its child `MouseArea` inside `Elevation` remains `enabled: true` and `visible: true`. For menus with many items (like the 11-item Colour scheme `SelectRow`), the invisible scaled `200px x ~45px` `MouseArea` sits directly over the right side of the row below it (blocking clicks on the `Dark theme` switch while leaving the left part of the row clickable).

## Scope (1 file)
1. `components/controls/Menu.qml`

## Exact Changes
- On `root` (`MouseArea`, around line 48): add `visible: expanded || opacity > 0`.
- On the inner `MouseArea` inside `Elevation { id: menu }` (around lines 99–103): set `enabled: root.expanded` and `hoverEnabled: root.expanded`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(controls): disable hit testing on collapsed menu overlay`.
