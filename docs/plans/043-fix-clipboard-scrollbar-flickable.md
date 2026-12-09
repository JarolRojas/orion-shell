# Plan 043 — Pass Required flickable Property to StyledScrollBar in ClipboardPopout.qml

## Goal
Fix runtime warning `Required property flickable was not initialized` in `modules/bar/popouts/ClipboardPopout.qml`.

## File to Edit
- `modules/bar/popouts/ClipboardPopout.qml`

## Exact Change
Around line 164 inside `ListView { id: listView }`, change:
```qml
ScrollBar.vertical: StyledScrollBar {}
```
to:
```qml
ScrollBar.vertical: StyledScrollBar {
    flickable: listView
}
```

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/bar/popouts/ClipboardPopout.qml` with Conventional Commit:
  `fix(clipboard): pass required flickable property to StyledScrollBar`
