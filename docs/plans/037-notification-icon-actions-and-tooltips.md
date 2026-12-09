# Plan 037 — Icon Notification Actions, Hover Tooltips & Concise Screenshot Body

## Goal
In floating notifications (`modules/notifications/Notification.qml`), render recognized action buttons (`edit`, `open`, `folder`, `copy`, `delete`) as clean Material icons with a floating hover tooltip pill showing the action's label (so labels never get truncated to `"E..."`), and add hover tooltips to `close`, `copy`, and any truncated text action. Also shorten the screenshot notification body in `tools/screenshot-finish.sh` so it fits cleanly.

## Files to Edit
1. `modules/notifications/Notification.qml`
2. `tools/screenshot-finish.sh`

## Exact Changes

### 1. `modules/notifications/Notification.qml`
- Add `import Caelestia.I18n` at the top imports.
- Add helper on `root`:
  ```qml
  function actionIconName(identifier: string): string {
      switch (identifier) {
      case "edit":
          return "edit";
      case "open":
          return "open_in_new";
      case "folder":
          return "folder_open";
      case "copy":
          return "content_copy";
      case "delete":
          return "delete";
      default:
          return "";
      }
  }
  ```
- On `ButtonRow { id: actions }`: set `z: 10` so button tooltips render above `body`/`summary`.
- Add a local `component ActionTooltip: StyledRect` inside `root`:
  - `property string text`
  - `property bool shown: false`
  - `visible: opacity > 0`
  - `opacity: shown && text.length > 0 ? 1 : 0`
  - `z: 50`
  - `anchors.bottom: parent.top; anchors.bottomMargin: 6; anchors.horizontalCenter: parent.horizontalCenter`
  - `implicitWidth: tipText.implicitWidth + Tokens.padding.small * 2`
  - `implicitHeight: tipText.implicitHeight + Tokens.padding.extraSmall * 2`
  - `radius: Tokens.rounding.full`
  - `color: Colours.palette.m3inverseSurface`
  - `StyledText { id: tipText; anchors.centerIn: parent; text: parent.text; color: Colours.palette.m3inverseOnSurface; font: Tokens.font.label.small }`
  - `Behavior on opacity { Anim { type: Anim.DefaultEffects } }`
- On the `close` `IconButton`: add `ActionTooltip { text: Tr.tr("Dismiss"); shown: parent.hovered }`.
- On the `copy` `IconButton`: add `ActionTooltip { text: Tr.tr("Copy"); shown: parent.hovered }`.
- Replace the `TextButton` inside `Repeater { model: root.modelData.actions }` with `ButtonBase { id: actionBtn }`:
  - `required property var modelData`
  - `readonly property string iconName: root.actionIconName(modelData.identifier)`
  - `readonly property bool isIconAction: iconName.length > 0`
  - `isRound: true; shapeMorph: true; fillWidth: true`
  - `padding: Tokens.padding.extraSmall`
  - `inactiveColour` and `inactiveOnColour` identical to the existing `TextButton`.
  - `implicitWidth: isIconAction ? implicitHeight : actionLabel.implicitWidth + Tokens.padding.medium * 2`
  - `implicitHeight: { const h = (isIconAction ? actionIcon.implicitHeight : actionLabel.implicitHeight) + padding * 2; return h % 2 !== 0 ? h + 1 : h; }`
  - `onClicked: modelData.invoke()`
  - Inside `actionBtn`:
    - `MaterialIcon { id: actionIcon; visible: actionBtn.isIconAction; anchors.centerIn: parent; anchors.verticalCenterOffset: 1; text: actionBtn.iconName; color: actionBtn.onColour; fontStyle: Tokens.font.icon.medium; fill: 1 }`
    - `StyledText { id: actionLabel; visible: !actionBtn.isIconAction; anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; anchors.margins: Tokens.padding.medium; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: actionBtn.modelData.text; color: actionBtn.onColour; font: actionBtn.font }`
    - `ActionTooltip { text: actionBtn.modelData.text; shown: actionBtn.hovered && (actionBtn.isIconAction || actionLabel.truncated) }`

### 2. `tools/screenshot-finish.sh`
- On line 40, replace `"$(basename "$dest") · Copied to clipboard"` with `"Saved & copied to clipboard"` so the notification text fits cleanly without truncation.

## Verification
- Run `./tools/check-gates.sh` and ensure exit 0.
- Commit only `modules/notifications/Notification.qml` and `tools/screenshot-finish.sh` with Conventional Commit:
  `feat(notifications): render icon actions with hover tooltips`
