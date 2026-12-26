import QtQuick

// How a notification comes and goes: `away` goes from 1 (not there) to 0 (in place), and `parts` turns it into a movement.
Item {
    id: root
    property Item card: null
    property int side: 1
    property string kind: Notes.motion
    property real away: 0
    property real push: 0              // dragged this far
    property bool waiting: false       // about to come: not to be seen yet
    readonly property bool still: !coming.running && !waiting
    readonly property real far: (card?.width ?? 0) + 40
    readonly property real a: Math.max(0, Math.min(1, away))

    // Only the kinds that stay in place fade: the others would look like they do not move
    readonly property real shown: waiting ? 0 : kind === "fade" || kind === "zoom" ? 1 - a
        : kind === "flip" ? (a > 0.97 ? 0 : 1) : kind === "drop" ? Math.min(1, (1 - a) * 4)
        : kind === "glitch" ? (a > 0.92 ? 0 : a > 0 && Math.sin(a * 71) < -0.55 ? 0.25 : 1) : 1
    readonly property list<QtObject> parts: [
        Scale {
            origin.x: root.kind === "zoom" ? (root.side > 0 ? root.card?.width ?? 0 : 0) : (root.card?.width ?? 0) / 2
            origin.y: root.kind === "unroll" ? 0 : (root.card?.height ?? 0) / 2
            xScale: root.kind === "zoom" ? 1 - 0.65 * root.away : root.kind === "glitch" ? 1 + 0.12 * root.a * Math.sin(root.a * 53) : 1
            yScale: root.kind === "zoom" ? 1 - 0.65 * root.away : root.kind === "unroll" ? 1 - root.a : 1
        },
        Rotation {
            origin.x: root.side > 0 ? root.card?.width ?? 0 : 0
            origin.y: (root.card?.height ?? 0) / 2
            axis { x: 0; y: 1; z: 0 }
            angle: root.kind === "flip" ? root.side * 90 * root.away : 0
        },
        Translate {
            x: root.push + (root.kind === "slide" || root.kind === "bounce" ? root.side * root.far * root.away
                : root.kind === "glitch" ? 46 * root.a * Math.sin(root.a * 97) : 0)
            y: root.kind === "drop" ? -90 * root.away : 0
        }
    ]

    function come(): void {
        going.stop();
        push = 0;
        away = 1;
        waiting = true;
        ready.restart();
    }
    function go(): void {
        ready.stop();
        coming.stop();
        waiting = false;
        going.start();
    }
    function stop(): void {
        if (waiting) return;
        coming.stop();
        away = 0;
    }
    // The window has to be on the screen first, or the beginning of the movement is not seen
    Timer { id: ready; interval: 90; onTriggered: { root.waiting = false; coming.restart(); } }
    NumberAnimation {
        id: coming
        target: root; property: "away"; to: 0
        duration: Theme.slow * ({ bounce: 2.2, drop: 1.8, flip: 1.5, zoom: 1.1, glitch: 1.2 }[root.kind] ?? 1)
        easing.type: ({ bounce: Easing.OutElastic, drop: Easing.OutBounce, flip: Easing.OutBack, zoom: Easing.OutBack, glitch: Easing.Linear })[root.kind] ?? Easing.OutCubic
        easing.amplitude: 1
        easing.period: 0.55
        easing.overshoot: 1.6
    }
    NumberAnimation { id: going; target: root; property: "away"; to: 1; duration: Theme.med; easing.type: Easing.InCubic }
}
