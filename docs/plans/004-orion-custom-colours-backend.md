# Plan 004: Orion Custom System Colours Backend & Opacity Defaults

## Goal
Persist custom overrides for the 5 core system colours in `services/OrionConfig.qml` (with 70%/40% first-run opacity defaults) and apply them live across the entire Material 3 palette in `services/Colours.qml`.

## Scope (2 files)
1. `services/OrionConfig.qml`
2. `services/Colours.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Add `import Caelestia.Config`.
- Add 5 string properties (default `""` = inherit active scheme): `customPrimary`, `customSecondary`, `customTertiary`, `customSurface`, `customOnSurface`.
- Add `readonly property bool hasCustomColours: customPrimary !== "" || customSecondary !== "" || customTertiary !== "" || customSurface !== "" || customOnSurface !== ""`.
- Add `signal customColoursChanged()`.
- Add `function normalizeHex(hex: string): var`: trim input; return `""` if empty; prepend `#` if 6 hex digits without `#`; if `/^#[0-9a-fA-F]{6}$/` matches return lowercase string, else return `null`.
- Add `function setCustomColour(role: string, hex: string): bool`: normalize `hex` (return `false` if `null`); map `role` (`"primary"`, `"secondary"`, `"tertiary"`, `"surface"`, `"onSurface"`) to the matching `custom*` property; if valid, update property, call `save()`, emit `customColoursChanged()`, return `true`.
- Add `function resetCustomColours(): void`: clear all 5 `custom*` properties to `""`, call `save()`, emit `customColoursChanged()`.
- Update `save()` and `storage.onLoaded` to read/write `customColours: { primary, secondary, tertiary, surface, onSurface }` alongside `barPosition`, emitting `customColoursChanged()` at the end of `onLoaded`.
- In `storage.onLoadFailed` (`FileViewError.FileNotFound`): also seed `GlobalConfig.appearance.transparency.enabled = true; GlobalConfig.appearance.transparency.base = 0.7; GlobalConfig.appearance.transparency.layers = 0.4;`.
- In `IpcHandler` (`target: "orion"`), expose `getCustomColours(): string` (JSON), `setCustomColour(role: string, hex: string): bool`, and `resetCustomColours(): void`.

### 2. `services/Colours.qml`
- Add `property var lastSchemeColours: null`.
- Add `function setScheme(name: string): void` calling `Quickshell.execDetached(["caelestia", "scheme", "set", "--notify", "-n", name]);`.
- Add helpers `clamp01(v: real): real` and `tone(c: color, l: real, satScale: real): color` (guard achromatic colors: `const h = c.hslHue < 0 ? 0 : c.hslHue; const s = c.hslHue < 0 ? 0 : clamp01(c.hslSaturation * satScale); return Qt.hsla(h, s, clamp01(l), 1);`).
- Add `function applyCustomOverrides(): void`:
  - First restore all base keys from `lastSchemeColours` onto `current` (if non-null).
  - Derive harmonious tokens when each `OrionConfig.custom*` is non-empty (`const isLight = currentLight;`):
    - `customPrimary`: `c = Qt.color(...)` -> set `m3primary`, `m3surfaceTint`, `m3primaryFixedDim`, `m3primary_paletteKeyColor` to `c`; `m3onPrimary = on(c)`; `cont = tone(c, isLight ? 0.88 : 0.28, 0.85)`; `m3primaryContainer = cont`; `m3onPrimaryContainer = on(cont)`; `m3primaryFixed = tone(c, 0.88, 0.9)`; `m3onPrimaryFixed = tone(c, 0.14, 0.9)`; `m3onPrimaryFixedVariant = tone(c, 0.30, 0.85)`; `m3inversePrimary = tone(c, isLight ? 0.80 : 0.42, 0.9)`.
    - `customSecondary`: set `m3secondary`, `m3secondaryFixedDim`, `m3secondary_paletteKeyColor`, `m3onSecondary = on(c)`, `m3secondaryContainer = tone(c, isLight ? 0.88 : 0.28, 0.8)`, `m3onSecondaryContainer = on(...)`, plus `m3secondaryFixed`, `m3onSecondaryFixed`, `m3onSecondaryFixedVariant`.
    - `customTertiary`: set `m3tertiary`, `m3tertiaryFixedDim`, `m3tertiary_paletteKeyColor`, `m3onTertiary = on(c)`, `m3tertiaryContainer = tone(c, isLight ? 0.88 : 0.28, 0.85)`, `m3onTertiaryContainer = on(...)`, plus `m3tertiaryFixed`, `m3onTertiaryFixed`, `m3onTertiaryFixedVariant`.
    - `customSurface`: `baseL = c.hslLightness`; `dir = baseL < 0.5 ? 1 : -1`; set `m3surface`, `m3background`, `m3surfaceDim` (`baseL - dir*0.02`), `m3surfaceContainerLowest` (`-0.03`), `m3surfaceContainerLow` (`+0.03`), `m3surfaceContainer` (`+0.06`), `m3surfaceContainerHigh` (`+0.10`), `m3surfaceContainerHighest` (`+0.14`), `m3surfaceBright` (`+0.18`), `m3surfaceVariant` (`+0.16`, sat `0.85`), `m3outlineVariant` (`+0.20`, sat `0.7`), `m3outline` (`+0.38`, sat `0.5`).
    - `customOnSurface`: set `m3onSurface = c`, `m3onBackground = c`, `m3onSurfaceVariant = tone(c, c.hslLightness > 0.5 ? c.hslLightness - 0.14 : c.hslLightness + 0.16, 0.75)`.
- In `load(data, isPreview)`: when `!isPreview`, store `lastSchemeColours = scheme.colours` and call `applyCustomOverrides()` at the end.
- Add `Connections { target: OrionConfig; function onCustomColoursChanged(): void { root.applyCustomOverrides(); } }`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(colours): add persisted custom system colour overrides`.
