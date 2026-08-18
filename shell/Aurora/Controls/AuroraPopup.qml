import QtQuick
import Aurora.Design

Item {
    id: root

    property var options: []
    property int current: 0
    property Item overlay: null

    readonly property string value:
        (current >= 0 && current < options.length) ? options[current] : ""

    signal picked(int index)

    implicitHeight: Tokens.size.popupH
    implicitWidth:  label.implicitWidth + chevron.width + Tokens.space.sm * 2

    opacity: enabled ? 1.0 : 0.4

    Rectangle {
        id: face
        anchors.fill: parent
        radius: Tokens.size.popupRadius

        color: root.open      ? Tokens.color.popupBgActive
             : faceHover.hovered ? Tokens.color.popupBgHover
                                 : Tokens.color.popupBg

        border.width: Tokens.size.hairline
        border.color: Tokens.color.popupBorder

        Behavior on color { ColorAnimation { duration: Tokens.motion.hover } }

        HoverHandler { id: faceHover }
    }

    Text {
        id: label
        anchors {
            left: parent.left
            leftMargin: Tokens.space.sm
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

    Item {
        id: chevron
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width:  Tokens.size.popupChevW
        height: Tokens.size.popupH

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
                c.moveTo(w * 0.34, h * 0.44); c.lineTo(w * 0.50, h * 0.30)
                c.lineTo(w * 0.66, h * 0.44)
                c.moveTo(w * 0.34, h * 0.57); c.lineTo(w * 0.50, h * 0.71)
                c.lineTo(w * 0.66, h * 0.57)
                c.stroke()
            }
        }
    }

    property bool open: false

    TapHandler {
        onTapped: {
            if (!root.overlay || root.options.length === 0) return
            sheet.anchorTo(root)
            root.open = true
        }
    }

    Item {
        id: catcher
        parent: root.overlay
        x: 0
        y: 0
        width:  root.overlay ? root.overlay.width  : 0
        height: root.overlay ? root.overlay.height : 0
        visible: root.open
        z: 9999

        TapHandler { onTapped: root.open = false }

        Rectangle {
            id: sheet

            width: Math.max(root.width, list.maxW
                          + Tokens.size.popupCheck + Tokens.space.lg)
            height: list.implicitHeight + Tokens.space.xs * 2
            radius: Tokens.size.popupSheetRadius

            color: Tokens.color.popupSheet
            border.width: Tokens.size.hairline
            border.color: Tokens.color.popupBorder

            function anchorTo(src) {
                const o = src.mapToItem(root.overlay, 0, 0)
                sheet.x = Math.max(Tokens.space.sm,
                          Math.min(o.x, root.overlay.width - sheet.width
                                      - Tokens.space.sm))
                const want = o.y - root.current * Tokens.size.popupRowH
                           - Tokens.space.xs
                sheet.y = Math.max(Tokens.space.sm,
                          Math.min(want, root.overlay.height - sheet.height
                                       - Tokens.space.sm))
            }

            Column {
                id: list
                anchors {
                    left: parent.left; right: parent.right
                    top: parent.top; topMargin: Tokens.space.xs
                }

                property real maxW: 0

                Repeater {
                    model: root.options

                    Item {
                        id: item
                        required property var modelData
                        required property int index

                        width: parent.width
                        height: Tokens.size.popupRowH

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin:  Tokens.space.xs
                            anchors.rightMargin: Tokens.space.xs
                            radius: Tokens.size.popupHiliteRadius
                            color: hov.hovered ? Tokens.color.accent : "transparent"
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: Tokens.space.sm + Tokens.space.xs
                                verticalCenter: parent.verticalCenter
                            }
                            text: "✓"
                            visible: item.index === root.current
                            color: hov.hovered ? "#ffffff" : Tokens.color.text
                            font {
                                family:    Tokens.font.pick(Tokens.font.body)
                                pixelSize: Tokens.font.body
                            }
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: Tokens.size.popupCheck + Tokens.space.xs
                                right: parent.right
                                rightMargin: Tokens.space.sm + Tokens.space.xs
                                verticalCenter: parent.verticalCenter
                            }
                            text: item.modelData
                            elide: Text.ElideRight
                            color: hov.hovered ? "#ffffff" : Tokens.color.text
                            font {
                                family:    Tokens.font.pick(Tokens.font.body)
                                pixelSize: Tokens.font.body
                                letterSpacing: Tokens.font.tracking(Tokens.font.body)
                            }
                            Component.onCompleted:
                                if (implicitWidth > list.maxW) list.maxW = implicitWidth
                        }

                        HoverHandler { id: hov }

                        TapHandler {
                            onTapped: {
                                root.current = item.index
                                root.picked(item.index)
                                root.open = false
                            }
                        }
                    }
                }
            }
        }
    }
}
