import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Aurora.Design

PanelWindow {
    id: bar

    anchors { top: true; left: true; right: true }
    implicitHeight: Tokens.size.barHeight
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: Tokens.size.barHeight

    Rectangle {
        anchors.fill: parent
        color: Tokens.color.glass

        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 1
            color: Tokens.color.glassBorder
        }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: Tokens.space.md
                rightMargin: Tokens.space.md
            }
            spacing: Tokens.space.lg

            Text {
                text: "Aurora"
                color: Tokens.color.text
                font {
                    family:    Tokens.font.pick(Tokens.font.body)
                    pixelSize: Tokens.font.body
                    letterSpacing: Tokens.font.tracking(Tokens.font.body)
                    weight:    Tokens.font.weightSemibold
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                id: clock
                color: Tokens.color.text
                font {
                    family:    Tokens.font.pick(Tokens.font.body)
                    pixelSize: Tokens.font.body
                    letterSpacing: Tokens.font.tracking(Tokens.font.body)
                    weight:    Tokens.font.weightMedium
                }

                Timer {
                    interval: 1000
                    running:  true
                    repeat:   true
                    triggeredOnStart: true
                    onTriggered: clock.text =
                        Qt.formatDateTime(new Date(), "d MMMM  HH:mm")
                }
            }
        }
    }
}
