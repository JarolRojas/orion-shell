# Plan 027: Point `builtinMediaGifs` to User-Downloaded Mascot GIFs

## Goal
Update `builtinMediaGifs` in `services/OrionConfig.qml` to list only Caelestia's original `Bongo Cat` and `Kuru Kuru` plus the user's 4 downloaded GIFs (`duck.gif`, `cat_1.gif`, `cat_2.gif`, `lisa.gif`).

## Scope (1 file)
1. `services/OrionConfig.qml`

## Exact Changes
- Replace `builtinMediaGifs` with:
  ```js
  [
      { name: "Bongo Cat", path: "root:/assets/bongocat.gif" },
      { name: "Kuru Kuru", path: "root:/assets/kurukuru.gif" },
      { name: "Duck", path: "root:/assets/mascots/duck.gif" },
      { name: "Cat 1", path: "root:/assets/mascots/cat_1.gif" },
      { name: "Cat 2", path: "root:/assets/mascots/cat_2.gif" },
      { name: "Lisa", path: "root:/assets/mascots/lisa.gif" }
  ]
  ```

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(dashboard): update mascot presets to user-downloaded GIFs`.
