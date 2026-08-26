import QtQuick
import Aurora.Design

Item {
    id: root

    property var model: []
    property real anchorX: 0
    property real anchorBottom: 0
    property bool open: false

    property real arrowAt: -1
    property bool flipX: false
    property bool flipY: false
    // Menu bar menuleri okla acilmaz; dock menuleri acilir.
    property bool showArrow: true
    property bool vertEdge: false
    property real arrowTarget: 0

    signal triggered(var entry)

    readonly property real panelX: main.x
    readonly property real panelY: main.y
    readonly property real panelW: main.width
    readonly property real panelH: main.height

    readonly property bool subOpen: sub.open
    readonly property real subX: sub.x
    readonly property real subY: sub.y
    readonly property real subW: sub.width
    readonly property real subH: sub.height

    onOpenChanged: if (!open) sub.open = false

    // Baska bir ikona sag tiklandiginda menu zaten acik oldugu icin
    // onOpenChanged tetiklenmez; alt menuyu model degisince de kapat.
    onModelChanged: sub.open = false

    anchors.fill: parent

    MenuPanel {
        id: main
        model: root.model
        anchorX: root.anchorX
        anchorBottom: root.anchorBottom
        showArrow: root.showArrow
        arrowAt: root.arrowAt
        flipX: root.flipX
        flipY: root.flipY
        vertEdge: root.vertEdge
        arrowTarget: root.arrowTarget
        open: root.open

        onTriggered: entry => {
            root.triggered(entry)
            root.open = false
        }

        onSubmenuRequested: (entry, rowY) => {
            sub.model = entry.submenu
            // Alt menu ana menunun YANINDA acilir, ustune binmez.
            // Saga sigmiyorsa sola dogru acilir (macOS davranisi).
            const spaceRight = root.width - (main.x + main.width)
            const openLeft = spaceRight < sub.width + Tokens.size.menuGap
            sub.flipX = openLeft
            // MenuPanel: flipX ise x = anchorX - width, degilse x = anchorX.
            sub.anchorX = openLeft ? main.x : main.x + main.width
            sub.anchorBottom = main.y + rowY + sub.height
                             + Tokens.size.menuPadY
            sub.open = true
        }

        onSubmenuDismissed: sub.open = false
    }

    MenuPanel {
        id: sub
        open: false
        showArrow: false

        onTriggered: entry => {
            root.triggered(entry)
            root.open = false
        }
    }
}
