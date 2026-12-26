import QtQuick

// The looks or the movements of the notifications, each one in small. A movement plays under the mouse.
Grid {
    id: root
    property var kinds: []
    property string current: ""
    property bool moving: false        // movements, not looks
    property var nameOf: kind => kind
    signal picked(string kind)
    columns: Math.max(2, Math.floor(width / 165))
    spacing: 8

    Repeater {
        model: root.kinds
        MouseArea {
            id: tile
            required property string modelData
            readonly property bool chosen: modelData === root.current
            width: (root.width - (root.columns - 1) * root.spacing) / root.columns
            height: 92
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: if (containsMouse && root.moving) motion.come()
            onClicked: root.picked(modelData)

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius
                color: tile.chosen ? Theme.accentSoft : tile.containsMouse ? Theme.surfaceHi : Theme.surface
                border.width: 1
                border.color: tile.chosen ? Theme.accent : Theme.border
            }
            Item {
                id: stage
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 1 }
                height: 62
                clip: true
                Item {
                    id: card
                    readonly property real zoom: 0.5
                    anchors.centerIn: parent
                    width: Math.min(120, parent.width - 24); height: 38
                    transform: motion.parts
                    opacity: motion.shown
                    NoteMotion { id: motion; card: card; side: Notes.side; kind: root.moving ? tile.modelData : "slide" }
                    NoteSkin {
                        id: skin
                        width: card.width / card.zoom; height: card.height / card.zoom
                        scale: card.zoom
                        transformOrigin: Item.TopLeft
                        rotation: tilt
                        kind: root.moving ? Notes.style : tile.modelData
                    }
                    Rectangle { x: 9; y: 10; width: 18; height: 18; radius: 5; color: skin.kind === "ticket" ? skin.tile : skin.light ? skin.ink : skin.hue; opacity: skin.light ? 0.7 : 1 }
                    Rectangle { x: 46; y: 12; width: card.width * 0.3; height: 4; radius: 2; color: skin.ink }
                    Rectangle { x: 46; y: 21; width: card.width * 0.48; height: 4; radius: 2; color: skin.dim }
                }
            }
            Text {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 }
                width: parent.width - 12
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.nameOf(tile.modelData)
                color: tile.chosen ? Theme.accent : Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 1
                font.weight: tile.chosen ? Font.DemiBold : Font.Normal
            }
        }
    }
}
