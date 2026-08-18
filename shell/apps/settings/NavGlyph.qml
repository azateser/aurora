import QtQuick
import Aurora.Design

Rectangle {
    id: root

    property string kind: ""
    property bool active: false

    readonly property var tints: ({
        "dock": "#5e5ce6",
        "look": "#1c1c1e",
        "wall": "#30b0c7",
        "disp": "#0a84ff",
        "gear": "#8e8e93"
    })

    width:  Tokens.size.setIconBox
    height: Tokens.size.setIconBox
    radius: width * 0.26

    color: root.active ? Qt.rgba(1, 1, 1, 0.22)
                       : (tints[kind] !== undefined ? tints[kind] : "#8e8e93")

    Canvas {
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d")
            c.reset()
            c.strokeStyle = "#ffffff"
            c.fillStyle   = "#ffffff"
            c.lineWidth = 1.3
            c.lineCap = "round"
            c.lineJoin = "round"
            const w = width, h = height

            c.beginPath()
            if (root.kind === "dock") {
                c.rect(w * 0.22, h * 0.26, w * 0.56, h * 0.34)
                c.stroke()
                c.beginPath()
                c.moveTo(w * 0.28, h * 0.74); c.lineTo(w * 0.72, h * 0.74)
                c.stroke()
            } else if (root.kind === "look") {
                c.arc(w * 0.5, h * 0.5, w * 0.26, 0, Math.PI * 2)
                c.stroke()
                c.beginPath()
                c.arc(w * 0.5, h * 0.5, w * 0.26, Math.PI * 0.5, Math.PI * 1.5)
                c.fill()
            } else if (root.kind === "wall") {
                c.rect(w * 0.22, h * 0.28, w * 0.56, h * 0.44)
                c.stroke()
                c.beginPath()
                c.moveTo(w * 0.30, h * 0.64); c.lineTo(w * 0.44, h * 0.46)
                c.lineTo(w * 0.58, h * 0.64)
                c.stroke()
            } else if (root.kind === "disp") {
                c.rect(w * 0.20, h * 0.26, w * 0.60, h * 0.40)
                c.stroke()
                c.beginPath()
                c.moveTo(w * 0.36, h * 0.76); c.lineTo(w * 0.64, h * 0.76)
                c.stroke()
            } else {
                c.arc(w * 0.5, h * 0.5, w * 0.20, 0, Math.PI * 2)
                c.stroke()
                for (let i = 0; i < 6; i++) {
                    const a = i * Math.PI / 3
                    c.beginPath()
                    c.moveTo(w * 0.5 + Math.cos(a) * w * 0.26,
                             h * 0.5 + Math.sin(a) * h * 0.26)
                    c.lineTo(w * 0.5 + Math.cos(a) * w * 0.34,
                             h * 0.5 + Math.sin(a) * h * 0.34)
                    c.stroke()
                }
            }
        }
    }
}
