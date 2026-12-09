# Plan 021: Taskbar Clock Calendar Popout

## Goal
Show an interactive Material 3 calendar popout whenever hovering over the clock/date in the taskbar, reusing the exact popout container, animations, and visual style of `modules/dashboard/dash/Calendar.qml` and the other taskbar popouts.

## Scope (3 files)
1. `modules/bar/popouts/ClockCalendar.qml` (new)
2. `modules/bar/popouts/Content.qml`
3. `modules/bar/Bar.qml`

## Exact Changes

### 1. `modules/bar/popouts/ClockCalendar.qml` (new)
- Follow the exact visual design, imports, tokens, `MonthGrid`, `DayOfWeekRow`, `MaterialShape.Sunny` + `Colouriser` today indicator, month slide/fade transitions, scroll wheel month switching, and middle-click / title-click reset-to-today from `modules/dashboard/dash/Calendar.qml`.
- Make it self-contained without requiring `ScreenState`:
  - `property date targetDate: new Date()`
  - `property date currentDate: targetDate`
  - `readonly property int currMonth: currentDate.getMonth()`, `currYear: currentDate.getFullYear()`
  - `readonly property int nonAnimCurrMonth: targetDate.getMonth()`, `nonAnimCurrYear: targetDate.getFullYear()`
  - `readonly property int animDirection: targetDate > currentDate ? -1 : 1`
- Set `implicitWidth: 276` and `implicitHeight: inner.implicitHeight` (no extra outer margins on `inner`, since `modules/bar/popouts/Content.qml` already wraps every popout with `anchors.margins: Tokens.padding.large`).
- Use `inner` `ColumnLayout` (`anchors.fill: parent`, `spacing: Tokens.spacing.small`) containing:
  1. Compact localized date subtitle (`StyledText` centered, `text: Time.format("dddd, d MMMM")`, `color: Colours.palette.m3onSurfaceVariant`, `font: Tokens.font.label.medium`, `font.capitalization: Font.Capitalize` or `Tokens.font.label.builders.medium.capitalisation(Font.Capitalize).build()`).
  2. Month navigation `RowLayout` (`chevron_left` `IconButton`, clickable `monthYearDisplay` button resetting `targetDate = new Date()`, `chevron_right` `IconButton`).
  3. `DayOfWeekRow` + animated `MonthGrid` with `MaterialShape.Sunny` + `Colouriser` today indicator.

### 2. `modules/bar/popouts/Content.qml`
- Register a new `Popout` entry inside `Item { id: content }`:
  ```qml
  Popout {
      name: "clock"
      sourceComponent: ClockCalendar {}
  }
  ```

### 3. `modules/bar/Bar.qml`
- In `checkPopout(y: real)` (after the `activeWindow` `else if` branch), add:
  ```qml
  } else if (id === "clock") {
      popouts.currentName = "clock";
      popouts.currentCenter = Qt.binding(() => (ch.item as Item).mapToItem(root, 0, (ch.item as Item).implicitHeight / 2).y);
      popouts.hasCurrent = true;
  }
  ```

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(bar): add interactive calendar popout on clock hover`.
