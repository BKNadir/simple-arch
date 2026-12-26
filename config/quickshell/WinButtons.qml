import QtQuick
import Quickshell

// Minimize and full screen, beside the cross of a window: the same as Super + X and Super + F.
Row {
    id: root
    property bool full: false          // the window is full screen
    property real size: 34

    component Button: MouseArea {
        id: button
        property string icon: ""
        property string action: ""
        width: root.size
        height: root.size
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["hyprctl", "eval", action])      // the click has made the window the active one
        Rectangle { anchors.fill: parent; radius: width / 2; color: button.containsMouse ? Theme.surfaceHi : "transparent" }
        Text { anchors.centerIn: parent; text: button.icon; color: Theme.fg; font.family: Theme.iconFont; font.pixelSize: Math.round(root.size / 2) }
    }
    Button { icon: "󰖰"; action: "qs_minimize()" }
    Button { icon: root.full ? "󰊔" : "󰊓"; action: "qs_fullscreen()" }
}
