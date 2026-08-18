import QtQuick
import Aurora.Design

Item {
    id: root

    property bool active: true

    signal closeClicked()
    signal minimizeClicked()
    signal zoomClicked()

    implicitWidth:  row.implicitWidth
    implicitHeight: Tokens.size.trafficDot

    Item {
        anchors.centerIn: parent
        width:  parent.width  + Tokens.size.trafficHoverPad * 2
        height: parent.height + Tokens.size.trafficHoverPad * 2
        HoverHandler { id: group }
    }

    Row {
        id: row
        anchors.fill: parent
        spacing: Tokens.size.trafficGap

        Repeater {
            model: [
                { key: "close", on: "#ed6a5f", rim: "#e24b41", ink: "#460804",
                  down: "#b15048", downRim: "#a14239", downInk: "#170101" },
                { key: "min",   on: "#f6be50", rim: "#e1a73e", ink: "#90591d",
                  down: "#b8923b", downRim: "#a67f36", downInk: "#532a0a" },
                { key: "zoom",  on: "#61c555", rim: "#2dac2f", ink: "#2a6218",
                  down: "#4a9741", downRim: "#428234", downInk: "#113107" }
            ]

            Rectangle {
                id: dot
                required property var modelData

                width:  Tokens.size.trafficDot
                height: Tokens.size.trafficDot
                radius: width / 2

                color: !root.active ? Tokens.color.trafficIdle
                     : press.pressed  ? modelData.down
                                      : modelData.on
                border.width: Tokens.size.hairline
                border.color: !root.active ? Tokens.color.trafficIdleBorder
                            : press.pressed ? modelData.downRim
                                            : modelData.rim

                Behavior on color { ColorAnimation { duration: Tokens.motion.state } }

                Canvas {
                    id: mark
                    anchors.fill: parent
                    opacity: group.hovered ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Tokens.motion.fade } }

                    onPaint: {
                        const c = getContext("2d")
                        c.reset()
                        const ink = press.pressed ? dot.modelData.downInk
                                                  : dot.modelData.ink
                        c.strokeStyle = ink
                        c.lineWidth = 1.25
                        c.lineCap = "round"
                        c.lineJoin = "round"
                        const w = width, h = height
                        const k = dot.modelData.key

                        c.beginPath()
                        if (k === "close") {
                            c.moveTo(w * 0.33, h * 0.33); c.lineTo(w * 0.67, h * 0.67)
                            c.moveTo(w * 0.67, h * 0.33); c.lineTo(w * 0.33, h * 0.67)
                            c.stroke()
                        } else if (k === "min") {
                            c.moveTo(w * 0.25, h * 0.50); c.lineTo(w * 0.75, h * 0.50)
                            c.stroke()
                        } else {
                            c.fillStyle = ink
                            c.moveTo(w * 0.26, h * 0.40)
                            c.lineTo(w * 0.26, h * 0.74)
                            c.lineTo(w * 0.60, h * 0.74)
                            c.closePath(); c.fill()
                            c.beginPath()
                            c.moveTo(w * 0.74, h * 0.60)
                            c.lineTo(w * 0.74, h * 0.26)
                            c.lineTo(w * 0.40, h * 0.26)
                            c.closePath(); c.fill()
                        }
                    }

                    Connections {
                        target: group
                        function onHoveredChanged() { mark.requestPaint() }
                    }
                    Connections {
                        target: press
                        function onPressedChanged() { mark.requestPaint() }
                    }
                }

                TapHandler {
                    id: press
                    onTapped: {
                        const k = dot.modelData.key
                        if (k === "close") root.closeClicked()
                        else if (k === "min") root.minimizeClicked()
                        else root.zoomClicked()
                    }
                }
            }
        }
    }
}
