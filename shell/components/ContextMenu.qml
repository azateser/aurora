import QtQuick
import Aurora.Design

// macOS tarzı bağlam menüsü: ana panel + tek seviye alt menü.
// Öğe biçimi: { label, kind, enabled, checked, submenu, act }
Item {
    id: root

    property var model: []
    property real anchorX: 0
    property real anchorBottom: 0
    property bool open: false

    // Okun ana panel içindeki yatay konumu (-1 = ortala)
    property real arrowAt: -1

    signal triggered(var entry)

    // Blur bölgesi için ana panelin geometrisi
    readonly property real panelX: main.x
    readonly property real panelY: main.y
    readonly property real panelW: main.width
    readonly property real panelH: main.height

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
            // anchorX artık sol kenar; alt menü ana panelin hemen
            // sağına yapışır ve satırın üst hizasından açılır.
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
