import QtQuick
import Aurora.Design

Item {
    id: root

    property var options: []
    property int current: 0
    readonly property string value:
        (current >= 0 && current < options.length) ? options[current] : ""

    signal picked(int index)

    implicitHeight: Tokens.size.popupH
    implicitWidth:  label.implicitWidth + chevron.width + Tokens.space.md * 2

    opacity: enabled ? 1.0 : 0.4

    Text {
        id: label
        anchors {
            right: chevron.left
            rightMargin: Tokens.space.sm
            verticalCenter: parent.verticalCenter
        }
        text: root.value
        color: Tokens.color.text
        font {
            family:    Tokens.font.pick(Tokens.font.body)
            pixelSize: Tokens.font.body
            letterSpacing: Tokens.font.tracking(Tokens.font.body)
        }
    }

    Rectangle {
        id: chevron
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width:  Tokens.size.popupH
        height: Tokens.size.popupH
        radius: Tokens.size.popupRadius
        color: Tokens.color.popupBg
        border.width: Tokens.size.hairline
        border.color: Tokens.color.popupBorder

        Canvas {
            anchors.fill: parent
            onPaint: {
                const c = getContext("2d")
                c.reset()
                c.strokeStyle = Tokens.color.textSecondary
                c.lineWidth = 1.5
                c.lineCap = "round"
                c.lineJoin = "round"
                const w = width, h = height
                c.beginPath()
                c.moveTo(w * 0.34, h * 0.44); c.lineTo(w * 0.50, h * 0.29)
                c.lineTo(w * 0.66, h * 0.44)
                c.moveTo(w * 0.34, h * 0.58); c.lineTo(w * 0.50, h * 0.73)
                c.lineTo(w * 0.66, h * 0.58)
                c.stroke()
            }
        }
    }

    TapHandler {
        onTapped: {
            if (root.options.length === 0) return
            const n = (root.current + 1) % root.options.length
            root.current = n
            root.picked(n)
        }
    }
}
