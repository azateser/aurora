import QtQuick
import Aurora.Design

Item {
    id: root

    property bool on: true
    property bool forward: false
    signal tapped()

    implicitWidth: Tokens.size.navArrowBox
    implicitHeight: Tokens.size.navArrowBox

    Canvas {
        id: mark
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d")
            c.reset()
            c.strokeStyle = root.on ? Tokens.color.navGlyph
                                    : Tokens.color.navGlyphOff
            c.lineWidth = 1.9
            c.lineCap = "round"
            c.lineJoin = "round"

            const cx = width / 2, cy = height / 2
            const dx = 3.2, dy = 5.2
            c.beginPath()
            if (root.forward) {
                c.moveTo(cx - dx, cy - dy)
                c.lineTo(cx + dx, cy)
                c.lineTo(cx - dx, cy + dy)
            } else {
                c.moveTo(cx + dx, cy - dy)
                c.lineTo(cx - dx, cy)
                c.lineTo(cx + dx, cy + dy)
            }
            c.stroke()
        }
        Connections {
            target: root
            function onOnChanged() { mark.requestPaint() }
        }
    }

    TapHandler { onTapped: if (root.on) root.tapped() }
}
