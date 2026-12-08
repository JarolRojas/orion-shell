# Plan 013: Change Hidden Drawer Exit Button Icon to `logout`

## Goal
Update the circular hidden drawer exit button icon in `modules/bar/Bar.qml` from `"close"` to `"logout"` (open doorway with exit arrow).

## Scope (1 file)
1. `modules/bar/Bar.qml`

## Exact Changes
- Inside `exitHiddenBtn` -> `MaterialIcon`, change `text: "close"` to `text: "logout"`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `style(bar): use logout icon on hidden drawer exit button`.
