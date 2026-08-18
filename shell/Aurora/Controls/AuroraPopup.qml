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
    implicitWidth:  label.implicitWidth + chevron.width + Tokens.space.md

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

    TapHandler { onTapped: menu.open = !menu.open }

    Item {
        id: menu

        property bool open: false

        parent: {
            let p = root
            while (p.parent) p = p.parent
            return p
        }

        anchors.fill: parent
        visible: menu.open
        z: 9999

        TapHandler {
            onTapped: menu.open = false
        }

        Rectangle {
            id: sheet

            readonly property point origin:
                root.mapToItem(menu, 0, 0)

            x: origin.x + root.width - width
            y: {
                const want = origin.y - root.current * Tokens.size.popupRowH
                            - Tokens.space.xs
                return Math.max(Tokens.space.sm,
                       Math.min(want, menu.height - height - Tokens.space.sm))
            }

            width: Math.max(root.width + Tokens.space.xl, list.maxW
                          + Tokens.size.popupCheck + Tokens.space.lg)
            height: list.implicitHeight + Tokens.space.xs * 2
            radius: Tokens.size.popupSheetRadius

            color: Tokens.color.popupSheet
            border.width: Tokens.size.hairline
            border.color: Tokens.color.popupBorder

            opacity: menu.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Tokens.motion.fade } }

            Column {
                id: list
                anchors {
                    left: parent.left; right: parent.right
                    top: parent.top; topMargin: Tokens.space.xs
                }

                property real maxW: 0

                Repeater {
                    model: root.options

                    Rectangle {
                        id: item
                        required property var modelData
                        required property int index

                        width: parent.width
                        height: Tokens.size.popupRowH
                        color: hov.hovered ? Tokens.color.accent : "transparent"

                        Text {
                            id: tick
                            anchors {
                                left: parent.left
                                leftMargin: Tokens.space.sm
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
                                leftMargin: Tokens.size.popupCheck
                                right: parent.right
                                rightMargin: Tokens.space.sm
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
                                menu.open = false
                            }
                        }
                    }
                }
            }
        }
    }
}
