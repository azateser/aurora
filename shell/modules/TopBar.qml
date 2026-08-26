import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Aurora.Design
import "../components"

// Menu bar. Olculer Figma macOS 27 kitinin 1512px masaustu frame'inden
// piksel piksel olculdu:
//   bar 34 yuksek, kenar bosluk 10, item 24 yuksek, hover kapsulu TAM
//   yuvarlak (radius 12), item ici yatay padding 10 (metin kutulari
//   arasi olculen bosluk 20.3), metin SF Pro 13 (cap-height 9.8).
//
// Sag grup: Wi-Fi, arama, denetim merkezi, ardindan tarih ve saat.
// Figma'da tarih ile saat tek ogenin icinde ve aralari 6px.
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

    // Durum ikonu ogesi: metin yerine vektor ikon tasir.
    component BarIconItem: Rectangle {
        id: iconItem

        property string kind: "wifi"
        signal activated

        implicitWidth:  glyph.implicitWidth + Tokens.size.barItemPadH * 2
        implicitHeight: Tokens.size.barItemH

        radius: Tokens.size.barItemRadius
        color: iconHover.hovered ? Tokens.color.barSel : "transparent"

        BarIcons {
            id: glyph
            anchors.centerIn: parent
            kind: iconItem.kind
            color: Tokens.color.barText
        }

        HoverHandler { id: iconHover }
        TapHandler { onTapped: iconItem.activated() }
    }

    Rectangle {
        anchors.fill: parent
        color: Tokens.color.glass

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
            BarIconItem { kind: "apple" }

            // Aktif uygulama adi. Figma'daki "Finder" 41.3px olculdu;
            // render karsilastirmasinda Bold -2.7%, Heavy +1.5% - kit
            // yorumundaki 860 agirligiyla uyumlu, Bold en yakin standart.
            BarItem {
                // TODO: aktif pencere adi - KWin toplevel takibi gerekiyor
                text: "Aurora"
                weight: Tokens.font.weightBold
            }

            // Uygulama menuleri. Figma: File, Edit, View, Item, Window, Help
            Repeater {
                model: ["File", "Edit", "View", "Item", "Window", "Help"]

                BarItem {
                    required property string modelData
                    text: modelData
                    weight: Tokens.font.weightRegular
                }
            }

            Item { Layout.fillWidth: true }

            // Sag grup: durum ikonlari ve saat
            BarIconItem { kind: "wifi" }
            BarIconItem { kind: "search" }
            BarIconItem { kind: "control" }

            // Tarih ve saat: Figma'da tek oge, aralarinda 6px.
            BarItem {
                id: clock
                weight: Tokens.font.weightMedium
                interactive: false

                Timer {
                    interval: 1000
                    running:  true
                    repeat:   true
                    triggeredOnStart: true
                    onTriggered: {
                        const now = new Date()
                        clock.text = Qt.formatDateTime(now, "ddd d MMM")
                                   + "  "
                                   + Qt.formatDateTime(now, "HH:mm")
                    }
                }
            }
        }
    }
}
