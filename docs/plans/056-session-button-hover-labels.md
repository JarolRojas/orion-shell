# Plan 056: Unfolding Hover Labels for Session Buttons

## Goal
Add a smooth horizontal unfolding pill label next to each button in `modules/session/Content.qml` that appears on hover, expanding toward the center of the screen based on `OrionConfig.barOnRight` (to the right when the bar is on the right and session is on the left; to the left when the bar is on the left and session is on the right).

## File to Edit (1 file only)

1. `modules/session/Content.qml`
   - Pass `labelText` to each `SessionButton`:
     - `logout`: `labelText: qsTr("Log out")`
     - `shutdown`: `labelText: qsTr("Shut down")`
     - `hibernate`: `labelText: qsTr("Hibernate")`
     - `reboot`: `labelText: qsTr("Reboot")`
   - Inside `component SessionButton: IconButton`:
     - Add `required property string labelText`.
     - Add a child `StyledRect` (`id: labelPill`) that unfolds horizontally on `button.hovered` using `x:` positioning ONLY (NEVER dynamic `anchors.left`/`anchors.right` with `OrionConfig`):
       ```qml
       StyledRect {
           id: labelPill

           readonly property real targetWidth: labelContent.implicitWidth + Tokens.padding.large * 2
           readonly property real gap: Tokens.spacing.medium

           anchors.verticalCenter: parent.verticalCenter
           x: OrionConfig.barOnRight ? button.width + gap : -width - gap
           width: button.hovered ? targetWidth : 0
           height: labelContent.implicitHeight + Tokens.padding.small * 2
           radius: Tokens.rounding.full
           color: Colours.tPalette.m3surfaceContainerHigh
           opacity: button.hovered ? 1 : 0
           visible: opacity > 0 && width > 1
           clip: true
           z: 10

           Behavior on width {
               Anim {
                   type: Anim.FastSpatial
               }
           }

           Behavior on opacity {
               Anim {
                   type: Anim.DefaultEffects
               }
           }

           StyledText {
               id: labelContent

               anchors.verticalCenter: parent.verticalCenter
               x: OrionConfig.barOnRight ? Tokens.padding.large : parent.width - width - Tokens.padding.large
               text: button.labelText
               color: Colours.palette.m3onSurface
               font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
           }
       }
       ```

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0, including zero dynamic `OrionConfig` `anchors.left`/`right` check).
- Stage ONLY `modules/session/Content.qml`.
- Commit with: `feat(session): add unfolding hover labels to session buttons`
- Do NOT edit `docs/` and do NOT run `git push`.
