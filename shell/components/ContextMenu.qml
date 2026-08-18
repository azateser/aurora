import QtQuick
import Aurora.Design

Item {
    id: root

    property var model: []
    property real anchorX: 0
    property real anchorBottom: 0
    property bool open: false

    property real arrowAt: -1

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

    anchors.fill: parent

    MenuPanel {
        id: main
        model: root.model
        anchorX: root.anchorX
        anchorBottom: root.anchorBottom
        arrowAt: root.arrowAt
        open: root.open

        onTriggered: entry => {
            root.triggered(entry)
            root.open = false
        }

        onSubmenuRequested: (entry, rowY) => {
            sub.model = entry.submenu
            sub.anchorX = main.x + main.width - Tokens.size.menuSubOverlap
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
