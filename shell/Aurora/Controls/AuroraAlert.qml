import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Aurora.Design
import Aurora.Services

// macOS uyari kutusu. Olculer Figma kitinden (Alert / Type=Side-by-side):
// 260x152, radius 10, padding 16/20/16, bolumler arasi 14.
// Ikon 64, baslik 13/700, aciklama 11/400, butonlar 110x32 radius 100.
// Tam ekran katman penceresi: dock'un PanelWindow'u yalnizca dock
// kalinligi kadar oldugu icin icinde acilan uyari ekranin ortasina
// gelemiyordu.
PanelWindow {
    id: root

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    visible: root.open || content.opacity > 0.01

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive
                                           : WlrKeyboardFocus.None
    // -1: baska pencerelerin rezerve ettigi alani da kapla, aksi halde
    // karartma dock'un ustunde bitiyor.
    exclusiveZone: -1

    property string title: ""
    property string message: ""
    property string acceptText: I18n.tr("common.ok")
    property string cancelText: I18n.tr("common.cancel")
    property url iconSource: ""
    property bool open: false

    signal accepted()
    signal rejected()

    // PanelWindow'un opacity'si yok; solma icerideki katmanda yapilir.
    Item {
        id: content
        anchors.fill: parent
        opacity: root.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
        }

        // Arka plani karartir ve disari tiklamayi yutar
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.18)
            MouseArea {
                anchors.fill: parent
                enabled: root.open
                onClicked: root.rejected()
            }
        }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width:  Tokens.size.alertWidth
        implicitHeight: column.implicitHeight
                      + Tokens.size.alertPadT + Tokens.size.alertPadB
        height: implicitHeight
        radius: Tokens.size.alertRadius
        color: Tokens.color.alertBg
        border.width: 1
        border.color: Tokens.color.alertBorder

        scale: root.open ? 1.0 : 0.92
        Behavior on scale {
            NumberAnimation { duration: 160; easing.type: Easing.OutBack }
        }

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            blurMax: Tokens.size.alertShadowBlur
            shadowBlur: 1.0
            shadowVerticalOffset: Tokens.size.alertShadowY
            shadowOpacity: Tokens.size.alertShadowOpacity
            shadowColor: "#000000"
        }

        Column {
            id: column
            anchors {
                left: parent.left;   leftMargin:  Tokens.size.alertPadH
                right: parent.right; rightMargin: Tokens.size.alertPadH
                top: parent.top;     topMargin:   Tokens.size.alertPadT
            }
            spacing: Tokens.size.alertGap

            Image {
                visible: String(root.iconSource) !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                width:  Tokens.size.alertIcon
                height: Tokens.size.alertIcon
                source: root.iconSource
                sourceSize.width:  Tokens.size.alertIcon * 4
                sourceSize.height: Tokens.size.alertIcon * 4
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                width: parent.width
                spacing: Tokens.size.alertTextGap

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.title
                    color: Tokens.color.alertTitle
                    font {
                        family:    Tokens.font.pick(Tokens.size.alertTitleSize)
                        pixelSize: Tokens.size.alertTitleSize
                        weight:    Tokens.font.weightBold
                    }
                }

                Text {
                    visible: root.message !== ""
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.message
                    color: Tokens.color.alertText
                    font {
                        family:    Tokens.font.pick(Tokens.size.alertTextSize)
                        pixelSize: Tokens.size.alertTextSize
                        weight:    Tokens.font.weightRegular
                    }
                }
            }

            // Figma: iki buton yan yana, aralik 8, her biri esit genislikte
            Row {
                width: parent.width
                spacing: Tokens.size.alertBtnGap

                component AlertButton: Rectangle {
                    property alias text: btnLabel.text
                    property bool primary: false
                    signal activated

                    width:  (column.width - Tokens.size.alertBtnGap) / 2
                    height: Tokens.size.alertBtnH
                    radius: height / 2
                    color: primary ? Tokens.color.accent
                                   : Tokens.color.alertBtnBg

                    Text {
                        id: btnLabel
                        anchors.centerIn: parent
                        color: parent.primary ? "#ffffff"
                                              : Tokens.color.alertTitle
                        font {
                            family:    Tokens.font.pick(Tokens.size.alertBtnFont)
                            pixelSize: Tokens.size.alertBtnFont
                            weight:    Tokens.font.weightMedium
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: parent.activated()
                    }
                }

                AlertButton {
                    text: root.cancelText
                    onActivated: root.rejected()
                }

                AlertButton {
                    text: root.acceptText
                    primary: true
                    onActivated: root.accepted()
                }
            }
        }
    }
    }
}
