import QtQuick
import Quickshell

// The notifications of one application: the last one in front of the others, a click unfolds them.
// Pushed towards its side of the screen, with the mouse or a finger, it is closed.
Item {
    id: root
    property var notes: []             // the newest first
    property bool flat: false
    property int side: Notes.side
    property bool open: false
    readonly property int count: notes.length
    readonly property alias hovered: hover.hovered
    readonly property bool held: hover.hovered || drag.active || notes.includes(Notes.replying)
    onCountChanged: if (count < 2) open = false

    implicitHeight: column.height + (open ? 0 : Math.min(count - 1, 2) * 6)
    Behavior on implicitHeight { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }

    // It leaves first, and what comes next is done after: a timer does it, animations stop while the screen is off
    property var after: null
    function leave(then: var): void {
        if (after) return;
        after = then;
        motion.go();
        closing.start();
    }
    function closeAll(): void { const shown = notes.slice(); leave(() => Notes.close(shown)); }
    Component.onCompleted: if (!flat) motion.come()
    Timer {
        id: closing
        interval: Theme.med
        onTriggered: {
            const then = root.after;
            root.after = null;
            again.start();      // before: what follows may take this stack away
            then();
        }
    }
    // Another one came in the meantime
    Timer { id: again; interval: 1; onTriggered: if (root.count > 0) root.flat ? motion.stop() : motion.come() }
    NoteMotion { id: motion; card: root; side: root.side }
    transform: motion.parts
    property real dragged: 1
    opacity: motion.shown * dragged
    SpringAnimation { id: back; target: motion; property: "push"; to: 0; spring: 4 * Theme.sk; damping: Math.min(1, 0.34 * Theme.dk) }

    HoverHandler { id: hover }
    DragHandler {
        id: drag
        target: null
        yAxis.enabled: false
        property real gone: 0
        onActiveTranslationChanged: if (active) {
            const x = activeTranslation.x;
            gone = x * root.side;
            motion.push = gone > 0 ? x : x / 5;        // it holds on the other way
            root.dragged = Math.max(0.25, 1 - Math.max(0, gone) / root.width);
        }
        onActiveChanged: {
            if (active) { motion.stop(); back.stop(); gone = 0; }
            else if (gone > 90) root.closeAll();
            else { root.dragged = 1; back.start(); }
        }
    }

    // Its colours only
    NoteSkin { id: skin; visible: false; critical: root.notes[0]?.critical ?? false }

    // The edges of those behind
    Repeater {
        model: root.open ? 0 : Math.min(root.count - 1, 2)
        Item {
            required property int index
            readonly property int inset: 14 * (index + 1)
            x: inset
            y: column.height + index * 6
            width: root.width - 2 * inset
            height: 6
            clip: true
            opacity: 0.8 - index * 0.25
            Glass { visible: !root.flat && skin.kind === "glass"; y: -44; width: parent.width; height: 50; radius: 16; strong: true }
            Rectangle {
                visible: !root.flat && skin.kind !== "glass"
                y: -44; width: parent.width; height: 50
                radius: skin.corner
                color: Qt.darker(skin.back, 1.25)
                border.width: skin.light ? 0 : 1
                border.color: skin.hue
            }
            Rectangle { visible: root.flat; y: -44; width: parent.width; height: 50; radius: 16; color: Theme.surfaceHi }
        }
    }

    Column {
        id: column
        width: root.width
        spacing: 6
        move: Transition { NumberAnimation { property: "y"; duration: Theme.med; easing.type: Easing.OutCubic } }

        // Unfolded: the name, folding again, closing them all
        Item {
            visible: root.open
            width: parent.width
            height: 32
            Glass { visible: !root.flat; anchors.fill: parent; radius: 16; strong: true }
            Text {
                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                text: (root.notes[0]?.app ?? "") + " · " + root.count
                textFormat: Text.PlainText
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 1
                font.weight: Font.DemiBold
            }
            Row {
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                spacing: 4
                CcButton { height: 24; icon: "󰅃"; onClicked: root.open = false }
                CcButton { height: 24; icon: "󰅖"; onClicked: root.closeAll() }
            }
        }
        Repeater {
            model: ScriptModel { values: root.open ? root.notes : root.notes.slice(0, 1) }
            NoteCard {
                id: card
                required property var modelData
                note: modelData
                width: column.width
                height: implicitHeight
                flat: root.flat
                count: root.open ? 1 : root.count
                // One more on the pile comes like the first, one that is unfolded only appears
                Component.onCompleted: {
                    if (!root.flat && motion.still && !root.after && note === root.notes[0] && Date.now() - note.time < 1000) own.come();
                    else appear.start();
                }
                property real faint: 1
                NumberAnimation { id: appear; target: card; property: "faint"; from: 0.3; to: 1; duration: Theme.med }
                NoteMotion { id: own; card: card; side: root.side }
                transform: own.parts
                opacity: own.shown * faint
                onUnfold: root.open = true
                onCloseAsked: {
                    if (!root.open || root.count < 2) root.closeAll();
                    else if (!gone.running) { gone.start(); own.go(); }
                }
                // One of several: it leaves alone, then the others move up
                Timer { id: gone; interval: Theme.med; onTriggered: Notes.close([card.note]) }
            }
        }
    }
}
