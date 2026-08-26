import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Aurora.Design

// Menu bar. Olculer macOS 27 Figma kitinden:
// yukseklik 34, ic padding 10/5, item 24px, radius 4, item padding 9,
// gruplar arasi 10, metin SF Pro 13/590 (uygulama adi 860).
PanelWindow {
    id: bar

    anchors { top: true; left: true; right: true }
    implicitHeight: Tokens.size.barHeight
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: Tokens.size.barHeight

    // Ortak menu bar ogesi: hover'da yuvarlak vurgu.
    component BarItem: Rectangle {
        id: item

        property alias text: label.text
        property int weight: Tokens.font.weightSemibold
        property bool interactive: true
        signal activated

        implicitWidth:  label.implicitWidth + Tokens.size.barItemPadH * 2
        implicitHeight: Tokens.size.barItemH

        radius: Tokens.size.barItemRadius
        color: (interactive && hover.hovered) ? Tokens.color.barSel
                                             : "transparent"

        Text {
            id: label
            anchors.centerIn: parent
            color: Tokens.color.barText
            font {
                family:    Tokens.font.pick(Tokens.size.barFontSize)
                pixelSize: Tokens.size.barFontSize
                letterSpacing: Tokens.font.tracking(Tokens.size.barFontSize)
                weight:    item.weight
            }
        }

        HoverHandler { id: hover; enabled: item.interactive }
        TapHandler {
            enabled: item.interactive
            onTapped: item.activated()
        }
    }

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
                leftMargin:   Tokens.size.barPadH
                rightMargin:  Tokens.size.barPadH
                topMargin:    Tokens.size.barPadV
                bottomMargin: Tokens.size.barPadV
            }
            spacing: 0

            // Apple menusu
            BarItem {
                text: ""
                weight: Tokens.font.weightRegular
            }

            // Aktif uygulama adi
            BarItem {
                // TODO: aktif pencere adi - KWin toplevel takibi gerekiyor
                text: "Aurora"
                weight: Tokens.font.weightBold
            }

            Item { Layout.fillWidth: true }

            // Sag grup: durum ogeleri
            RowLayout {
                spacing: Tokens.size.barTrailGap
                Layout.rightMargin: Tokens.size.barItemPadH

                // TODO: Wi-Fi, ses, batarya, Control Center ikonlari

                BarItem {
                    id: clock
                    text: ""
                    weight: Tokens.font.weightMedium
                    interactive: false

                    Timer {
                        interval: 1000
                        running:  true
                        repeat:   true
                        triggeredOnStart: true
                        onTriggered: clock.text =
                            Qt.formatDateTime(new Date(), "ddd d MMM  HH:mm")
                    }
                }
            }
        }
    }
}
