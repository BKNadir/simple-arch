import QtQuick
import Quickshell

// Control center: notifications (place on the screen, do not disturb, sound, test).
Column {
    id: root
    width: parent ? parent.width : 800
    spacing: 16
    readonly property real w: Math.min(width, 760)

    // The one before goes first, or the new one would join it without moving
    function test(): void {
        Notes.close(Notes.all.filter(x => x.app === I18n.t("CONTROL_CENTER") && x.popup));
        soon.restart();
    }
    Timer { id: soon; interval: 200; onTriggered: root.send() }
    function send(): void {
        Quickshell.execDetached(["notify-send", "-e", "-a", I18n.t("CONTROL_CENTER"), "-i", "preferences-desktop-notification", I18n.t("NOTIF_TEST_TITLE"), I18n.t("NOTIF_TEST_BODY")]);
    }

    CcCard {
        width: root.w
        CcRow {
            icon: "󰹑"
            label: I18n.t("NOTIF_PLACE")
            hint: I18n.t("NOTIF_PLACE_HINT")
        }
        Item {
            width: parent.width
            height: picker.height + 16
            PlacePicker {
                id: picker
                anchors.horizontalCenter: parent.horizontalCenter
                width: implicitWidth
                height: implicitHeight
                place: Notes.place
                onPicked: place => { Settings.data.notifyPlace = place; root.test(); }
            }
        }
        CcRow { icon: "󰏘"; label: I18n.t("NOTIF_STYLE"); separator: false }
        NoteLookPicker {
            width: parent.width
            bottomPadding: 14
            kinds: Notes.styles
            current: Notes.style
            nameOf: k => I18n.t("NOTIF_STYLE_" + k.toUpperCase())
            onPicked: k => { Settings.data.notifyStyle = k; root.test(); }
        }
        CcRow { icon: "󰑮"; label: I18n.t("NOTIF_MOTION"); separator: false }
        NoteLookPicker {
            width: parent.width
            bottomPadding: 14
            moving: true
            kinds: Notes.motions
            current: Notes.motion
            nameOf: k => I18n.t("NOTIF_MOTION_" + k.toUpperCase())
            onPicked: k => { Settings.data.notifyMotion = k; root.test(); }
        }
        CcRow {
            icon: "󰂛"
            label: I18n.t("DND")
            hint: I18n.t("DND_HINT")
            Toggle { checked: ShellState.dnd; onToggled: ShellState.dnd = !ShellState.dnd }
        }
        CcRow {
            icon: "󰂞"
            label: I18n.t("NOTIF_SOUND")
            Toggle { checked: Settings.data.notifySound; onToggled: Settings.data.notifySound = !Settings.data.notifySound }
        }
        CcRow {
            icon: "󰓃"
            label: I18n.t("NOTIF_SOUND_TITLE")
            value: NotifySound.labelOf(Settings.data.notifySoundFile)
            clickable: true
            onClicked: ShellState.openControl("son")
        }
        CcRow {
            icon: "󰎟"
            label: I18n.t("NOTIF_SEND_TEST")
            separator: false
            CcButton {
                text: I18n.t("TEST")
                onClicked: root.test()
            }
        }
    }
}
