import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

// What a notification is drawn on, and the colours that go with it. See Notes.styles.
Item {
    id: root
    property string kind: Notes.style
    property bool critical: false
    property bool hovered: false

    readonly property color hue: critical ? Theme.bad : Theme.accent
    readonly property bool light: ["comic", "ticket", "postit"].includes(kind)
    readonly property color ink: light ? "#15161f" : kind === "terminal" ? hue : Theme.fg
    readonly property color dim: light ? Qt.rgba(0.08, 0.09, 0.12, 0.65) : kind === "terminal" ? Qt.rgba(hue.r, hue.g, hue.b, 0.65) : Theme.fgDim
    readonly property string font: kind === "terminal" ? Theme.iconFont : Theme.font
    readonly property color tile: light ? Qt.rgba(0, 0, 0, 0.1) : Theme.surface      // under the picture
    readonly property color back: kind === "comic" ? hue : kind === "ticket" ? "#f3ecdf" : kind === "postit" ? paper : "#0b0c12"
    readonly property color paper: critical ? "#ffb3bd" : "#ffe58a"
    readonly property real corner: ({ terminal: 4, comic: 6, ticket: 10, postit: 2, line: 6 })[kind] ?? Theme.radiusLg - 4
    readonly property real tilt: kind === "postit" ? -1.2 : 0

    component Skin: Loader {
        property string of: ""
        anchors.fill: parent
        active: root.kind === of
    }

    Skin {
        of: "glass"
        sourceComponent: Glass {
            radius: root.corner
            strong: true
            border.color: root.critical ? Theme.bad : root.hovered ? Theme.borderHi : Theme.border
        }
    }
    // A tube of light that breathes
    Skin {
        of: "neon"
        sourceComponent: Item {
            RectangularShadow {
                anchors.fill: parent
                radius: root.corner
                blur: 14
                spread: 1
                color: root.hue
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: Theme.tk > 0
                    NumberAnimation { from: 0.35; to: 0.85; duration: 1300; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.85; to: 0.35; duration: 1300; easing.type: Easing.InOutSine }
                }
            }
            Rectangle { anchors.fill: parent; radius: root.corner; color: "#08090f"; border.width: 2; border.color: root.hue }
            Rectangle { anchors.fill: parent; anchors.margins: 2; radius: root.corner - 2; color: "transparent"; border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.35) }
        }
    }
    Skin {
        of: "terminal"
        sourceComponent: Rectangle {
            radius: root.corner
            color: "#050806"
            border.width: 1
            border.color: root.hue
            clip: true
            Column {
                anchors { fill: parent; margins: 2 }
                clip: true
                Repeater {
                    model: Math.ceil(root.height / 4)
                    Item { width: root.width; height: 4; Rectangle { width: parent.width; height: 1; color: root.hue; opacity: 0.07 } }
                }
            }
        }
    }
    // Thick outline and a hard shadow
    Skin {
        of: "comic"
        sourceComponent: Item {
            Rectangle { x: 5; y: 5; width: parent.width - 5; height: parent.height - 5; radius: root.corner; color: "#0b0b10" }
            Rectangle {
                x: root.hovered ? 2 : 0; y: x
                width: parent.width - 5; height: parent.height - 5
                radius: root.corner
                color: root.hue
                border.width: 3
                border.color: "#0b0b10"
                Behavior on x { NumberAnimation { duration: Theme.fast } }
            }
        }
    }
    // The picture on the stub, torn along the dots
    Skin {
        of: "ticket"
        sourceComponent: Shape {
            id: ticket
            readonly property real cut: 76
            readonly property real r: 10
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: root.hue
                startX: ticket.r; startY: 0
                PathLine { x: ticket.cut - 8; y: 0 }
                PathArc { x: ticket.cut; y: 8; radiusX: 8; radiusY: 8; direction: PathArc.Counterclockwise }
                PathLine { x: ticket.cut; y: ticket.height - 8 }
                PathArc { x: ticket.cut - 8; y: ticket.height; radiusX: 8; radiusY: 8; direction: PathArc.Counterclockwise }
                PathLine { x: ticket.r; y: ticket.height }
                PathArc { x: 0; y: ticket.height - ticket.r; radiusX: ticket.r; radiusY: ticket.r }
                PathLine { x: 0; y: ticket.r }
                PathArc { x: ticket.r; y: 0; radiusX: ticket.r; radiusY: ticket.r }
            }
            ShapePath {
                strokeWidth: -1
                fillColor: root.back
                startX: ticket.cut + 8; startY: 0
                PathLine { x: ticket.width - ticket.r; y: 0 }
                PathArc { x: ticket.width; y: ticket.r; radiusX: ticket.r; radiusY: ticket.r }
                PathLine { x: ticket.width; y: ticket.height - ticket.r }
                PathArc { x: ticket.width - ticket.r; y: ticket.height; radiusX: ticket.r; radiusY: ticket.r }
                PathLine { x: ticket.cut + 8; y: ticket.height }
                PathArc { x: ticket.cut; y: ticket.height - 8; radiusX: 8; radiusY: 8; direction: PathArc.Counterclockwise }
                PathLine { x: ticket.cut; y: 8 }
                PathArc { x: ticket.cut + 8; y: 0; radiusX: 8; radiusY: 8; direction: PathArc.Counterclockwise }
            }
            ShapePath {
                strokeWidth: 2
                strokeColor: Qt.rgba(0, 0, 0, 0.45)
                strokeStyle: ShapePath.DashLine
                dashPattern: [1.5, 2.5]
                fillColor: "transparent"
                startX: ticket.cut; startY: 12
                PathLine { x: ticket.cut; y: ticket.height - 12 }
            }
        }
    }
    // Paper, held by a piece of tape
    Skin {
        of: "postit"
        sourceComponent: Item {
            RectangularShadow { anchors.fill: parent; offset.y: 5; blur: 14; color: Qt.rgba(0, 0, 0, 0.5) }
            Rectangle {
                anchors.fill: parent
                radius: root.corner
                gradient: Gradient {
                    GradientStop { position: 0; color: root.paper }
                    GradientStop { position: 1; color: Qt.darker(root.paper, 1.09) }
                }
            }
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: -7; width: 78; height: 17; rotation: 2; color: Qt.rgba(1, 1, 1, 0.5); border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.3) }
        }
    }
    // Two lights that cross slowly
    Skin {
        of: "aurora"
        sourceComponent: Item {
            Rectangle { anchors.fill: parent; radius: root.corner; color: "#0a0b13" }
            Rectangle {
                id: lights
                property real t: 0.3
                anchors.fill: parent
                radius: root.corner
                opacity: 0.55
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: root.hue }
                    GradientStop { position: lights.t; color: Qt.rgba(0.04, 0.05, 0.1, 1) }
                    GradientStop { position: 1; color: root.critical ? Theme.bad : Theme.accent2 }
                }
                SequentialAnimation on t {
                    loops: Animation.Infinite
                    running: Theme.tk > 0
                    NumberAnimation { from: 0.25; to: 0.75; duration: 3200; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.75; to: 0.25; duration: 3200; easing.type: Easing.InOutSine }
                }
            }
            Rectangle { anchors.fill: parent; radius: root.corner; color: "transparent"; border.width: 1; border.color: Theme.borderHi }
        }
    }
    // Almost nothing: a line of colour
    Skin {
        of: "line"
        sourceComponent: Item {
            Rectangle { anchors.fill: parent; radius: root.corner; color: Qt.rgba(0.04, 0.04, 0.07, 0.9) }
            Rectangle { width: 4; height: parent.height; radius: 2; gradient: Gradient { GradientStop { position: 0; color: root.hue } GradientStop { position: 1; color: root.critical ? Theme.bad : Theme.accent2 } } }
        }
    }
}
