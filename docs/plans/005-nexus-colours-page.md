# Plan 005: Nexus Colours Page (`ColourSelect.qml`)

## Goal
Replace the placeholder in `modules/nexus/pages/wallandstyle/ColourSelect.qml` with a full Material 3 Nexus Colours page allowing users to switch base schemes, toggle Dark/Light mode, customize the 5 recurring system colours (swatches + custom `#RRGGBB` hex input), and reset to scheme defaults.

## Scope (1 file)
1. `modules/nexus/pages/wallandstyle/ColourSelect.qml`

## Exact Changes
- Keep `pragma ComponentBehavior: Bound`, `PageBase { id: root; title: Tr.tr("Colours"); isSubPage: true }`, and imports `QtQuick`, `QtQuick.Layouts`, `Caelestia.Config`, `Caelestia.I18n`, `qs.components`, `qs.components.controls`, `qs.services`, `qs.modules.nexus.common`.
- Main layout: `ColumnLayout { anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; width: root.cappedWidth; spacing: Tokens.spacing.extraSmall / 2 }`.
- **Section 1 — Scheme** (`SectionHeader { first: true; text: Tr.tr("Scheme") }`):
  - `readonly property list<MenuItem> schemeItems` with `value` + display `text` + `icon: "palette"` for: `"dynamic"` (`"Dynamic (Wallpaper)"`), `"catppuccin"` (`"Catppuccin"`), `"dracula"` (`"Dracula"`), `"nord"` (`"Nord"`), `"tokyonight"` (`"Tokyo Night"`), `"rosepine"` (`"Rose Pine"`), `"gruvbox"` (`"Gruvbox"`), `"everforest"` (`"Everforest"`), `"onedark"` (`"One Dark"`), `"caelestia"` (`"Caelestia"`), `"solarized"` (`"Solarized"`).
  - `SelectRow { first: true; label: Tr.tr("Colour scheme"); subtext: Tr.tr("Base palette applied across the shell"); menuItems: root.schemeItems; active: root.schemeItems.find(i => i.value === Colours.scheme) ?? root.schemeItems[0]; onSelected: item => Colours.setScheme(item.value) }`.
  - `ToggleRow { last: true; text: Tr.tr("Dark theme"); subtext: Tr.tr("Switch between dark and light base modes"); checked: !Colours.light; onToggled: Colours.setMode(checked ? "dark" : "light") }`.
- **Section 2 — System colours** (`SectionHeader { text: Tr.tr("System colours") }`):
  - Live palette preview card (`ConnectedRect { first: true; Layout.fillWidth: true }`) showing 5 labelled rounded pills (`Primary`, `Secondary`, `Tertiary`, `Surface`, `Text`) bound live to `Colours.palette.m3primary`, `m3secondary`, `m3tertiary`, `m3surface`, `m3onSurface` with contrasting `Colours.on(...)` text.
  - Inline `component ColourRoleRow: ConnectedRect` with properties `required property string role`, `required property string title`, `required property string subtext`, `required property color activeColor`, `required property string customHex`, `required property list<string> swatches`:
    - Top `RowLayout`: circular live preview (`StyledRect` 28x28, `radius: Tokens.rounding.full`, `color: activeColor`, subtle 1px border `Colours.palette.m3outlineVariant`), Title + Subtext column (`Layout.fillWidth: true`), compact `StyledTextField` (`type: StyledTextField.Filled`, `Layout.preferredWidth: 108`, `verticalPadding: Tokens.padding.small`, `horizontalPadding: Tokens.padding.medium`, `maximumLength: 7`, `text: customHex !== "" ? customHex : activeColor.toString()`, `validate: /^#?[0-9a-fA-F]{6}$/`, `onEditingFinished: { if (text.trim() === "") OrionConfig.setCustomColour(role, ""); else if (valid) OrionConfig.setCustomColour(role, text); }`), and compact `IconButton` (`icon: "restart_alt"`, `type: IconButton.Text`, `visible: customHex !== ""`, `onClicked: OrionConfig.setCustomColour(role, "")`).
    - Bottom `Flow` (`Layout.fillWidth: true`, `spacing: Tokens.spacing.small`) with `Repeater { model: swatches }` rendering clickable circular `StyledRect` swatches (26x26, `radius: Tokens.rounding.full`, `color: modelData`, crisp outer/inner ring `border.width: isSelected ? 2 : 1`, `border.color: isSelected ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant`, `StateLayer { onClicked: OrionConfig.setCustomColour(rowRoot.role, modelData) }`).
  - Instantiate 5 `ColourRoleRow` items (with `last: true` on the 5th):
    1. `"primary"` — `"Primary accent"` / `"Main accent colour, active buttons & highlights"` — swatches: `["#c2c1ff", "#7aa2f7", "#38bdf8", "#34d399", "#fbbf24", "#fb7185", "#c084fc", "#f43f5e", "#f4f4f5"]`
    2. `"secondary"` — `"Secondary accent"` / `"Secondary controls, pills & sliders"` — swatches: `["#c6c4e0", "#94a3b8", "#a5b4fc", "#5eead4", "#86efac", "#fdba74", "#fda4af", "#d8b4fe"]`
    3. `"tertiary"` — `"Tertiary accent"` / `"Complementary accents & badges"` — swatches: `["#f5b2e0", "#fcd34d", "#6ee7b7", "#fb923c", "#a78bfa", "#60a5fa", "#f87171", "#a3e635"]`
    4. `"surface"` — `"Surface & background"` / `"Base tint for bar, drawers, launcher & cards"` — swatches: `["#131317", "#18181b", "#0f172a", "#111a16", "#1c1917", "#191114", "#09090b", "#f4f5f7"]`
    5. `"onSurface"` — `"Text & icons"` / `"Foreground labels, clock & glyphs"` — swatches: `["#ffffff", "#f1f5f9", "#e5e1e7", "#f5efe6", "#ecfdf5", "#18181b"]`
- **Section 3 — Reset** (`SectionHeader { text: Tr.tr("Reset") }`):
  - `RowButton { first: true; last: true; icon: "restart_alt"; text: Tr.tr("Reset custom colours"); subtext: Tr.tr("Restore all colours from the active scheme"); disabled: !OrionConfig.hasCustomColours; onClicked: OrionConfig.resetCustomColours() }`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(nexus): implement Colours page with schemes and custom colour overrides`.
