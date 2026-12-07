import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Aurora.Design
import Aurora.Services

// macOS 26/27'nin Spotlight "Applications" gorunumu. Eski tam ekran
// Launchpad kaldirildi; yerine panel geldi. Dogrulanmis davranis:
//   - panel, tam ekran degil
//   - 7 sutunlu izgara (26.1'de 5'ten 7'ye cikarildi)
//   - arama solda, ustte kategori cipleri
//   - klasor yok, sayfa noktasi yok, suruklemeyle duzenleme yok
//   - kaydirarak gezinme, ok tuslari + Return ile acma
//
// Piksel olculeri yayimlanmadigi ve Figma kitinde bu ekran olmadigi
// icin olculer kitin mevcut tokenlerinden turetildi (menu zemini,
// radius, SF Pro 13).
PanelWindow {
    id: root

    property bool open: false

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    visible: root.open || content.opacity > 0.01

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive
                                           : WlrKeyboardFocus.None
    // -1: baska pencerelerin rezerve ettigi alani da kapla, aksi halde
    // karartma dock'un ustunde bitiyor.
    exclusiveZone: -1

    property string query: ""
    property string activeCategory: ""

    // macOS: ustte son kullanilanlardan turetilen oneriler satiri.
    // Yalnizca arama bos ve kategori secilmemisken gorunur.
    readonly property var suggestions: {
        if (query.trim() !== "" || activeCategory !== "") return []
        const out = []
        for (const id of Apps.recentIds) {
            const a = Apps.allApps.find(x => x.id === id)
            if (a) out.push(a)
            if (out.length >= Tokens.size.appsColumns) break
        }
        return out
    }

    readonly property var filtered: {
        const q = query.trim().toLowerCase()
        const cat = activeCategory
        const out = []
        for (const a of Apps.allApps) {
            if (cat !== "" && a.category !== cat) continue
            if (q !== "" && a.name.toLowerCase().indexOf(q) < 0) continue
            out.push(a)
        }
        return out
    }

    function close() {
        root.open = false
        root.query = ""
        root.activeCategory = ""
    }

    function launch(app) {
        Apps.activate(app)
        root.close()
    }

    // Tek hucre tanimi: izgara ve oneriler ayni gorunumu paylasir.
    component AppCell: Item {
        property var app: null
        signal activated

        Rectangle {
            anchors.fill: parent
            anchors.margins: Tokens.size.appsCellInset
            radius: Tokens.size.appsCellRadius
            color: cellMouse.containsMouse ? Tokens.color.btnBg
                                           : "transparent"
        }

        Column {
            anchors.centerIn: parent
            spacing: Tokens.size.appsIconGap

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                width:  Tokens.size.appsIcon
                height: Tokens.size.appsIcon
                source: app ? (app.icon || "") : ""
                sourceSize.width:  Tokens.size.appsIcon * 3
                sourceSize.height: Tokens.size.appsIcon * 3
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: true
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.parent.width - Tokens.size.appsCellInset * 2
                horizontalAlignment: Text.AlignHCenter
                // macOS: tek satir, sigmayan uc nokta ile kesilir.
                text: app ? app.name : ""
                color: Tokens.color.menuLabel
                elide: Text.ElideRight
                maximumLineCount: 1
                font {
                    family: Tokens.font.pick(Tokens.size.appsLabelFont)
                    pixelSize: Tokens.size.appsLabelFont
                }
            }
        }

        MouseArea {
            id: cellMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.activated()
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: root.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.18)
            MouseArea {
                anchors.fill: parent
                enabled: root.open
                onClicked: root.close()
            }
        }

        Rectangle {
            id: panel
            anchors.centerIn: parent
            width:  Tokens.size.appsPanelW
            height: Tokens.size.appsPanelH
            radius: Tokens.size.appsRadius
            color: Tokens.color.menuBg
            border.width: 1
            border.color: Tokens.color.menuBorder

            scale: root.open ? 1.0 : 0.96
            Behavior on scale {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: Tokens.size.menuShadowBlurMax
                shadowBlur: 1.0
                shadowVerticalOffset: Tokens.size.menuShadowY
                shadowOpacity: Tokens.size.menuShadowOpacity
                shadowColor: "#000000"
            }

            Column {
                anchors.fill: parent
                anchors.margins: Tokens.size.appsPad
                spacing: Tokens.size.appsGap

                // Arama satiri: macOS'ta solda
                Item {
                    width: parent.width
                    height: Tokens.size.appsSearchH

                    Text {
                        id: searchGlyph
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⌕"
                        color: Tokens.color.textSecondary
                        font.pixelSize: Tokens.size.appsSearchGlyph
                    }

                    TextInput {
                        id: search
                        anchors {
                            left: searchGlyph.right
                            leftMargin: Tokens.size.appsGap
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        text: root.query
                        onTextChanged: root.query = text
                        color: Tokens.color.menuLabel
                        selectByMouse: true
                        font {
                            family:    Tokens.font.pick(Tokens.size.appsSearchFont)
                            pixelSize: Tokens.size.appsSearchFont
                        }

                        Text {
                            anchors.fill: parent
                            visible: search.text === ""
                            verticalAlignment: Text.AlignVCenter
                            text: I18n.tr("common.search")
                            color: Tokens.color.textTertiary
                            font: search.font
                        }

                        Keys.onEscapePressed: root.close()
                        Keys.onReturnPressed:
                            if (root.filtered.length > 0)
                                root.launch(root.filtered[0])
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Tokens.color.menuSeparator
                }

                // Kategori cipleri: yatay, otomatik, duzenlenemez
                Flickable {
                    width: parent.width
                    height: Tokens.size.appsChipH
                    contentWidth: chipRow.width
                    flickableDirection: Flickable.HorizontalFlick
                    clip: true

                    Row {
                        id: chipRow
                        spacing: Tokens.size.appsChipGap

                        Repeater {
                            model: [""].concat(Apps.categories)

                            Rectangle {
                                required property var modelData

                                readonly property bool active:
                                    root.activeCategory === modelData

                                height: Tokens.size.appsChipH
                                width:  chipText.implicitWidth
                                      + Tokens.size.appsChipPad * 2
                                radius: height / 2
                                color: active ? Tokens.color.accent
                                              : Tokens.color.btnBg

                                Text {
                                    id: chipText
                                    anchors.centerIn: parent
                                    text: modelData === "" ? I18n.tr("launcher.all")
                                          : I18n.tr("launcher.category." + modelData)
                                    color: parent.active ? "#ffffff"
                                                         : Tokens.color.menuLabel
                                    font {
                                        family: Tokens.font.pick(Tokens.size.appsChipFont)
                                        pixelSize: Tokens.size.appsChipFont
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.activeCategory = modelData
                                }
                            }
                        }
                    }
                }

                // Oneriler: son kullanilanlar, tek satir
                Column {
                    width: parent.width
                    visible: root.suggestions.length > 0
                    spacing: Tokens.size.appsGap

                    Text {
                        text: I18n.tr("launcher.suggestions")
                        color: Tokens.color.textSecondary
                        font {
                            family: Tokens.font.pick(Tokens.size.appsChipFont)
                            pixelSize: Tokens.size.appsChipFont
                            weight: Tokens.font.weightSemibold
                        }
                    }

                    Row {
                        Repeater {
                            model: root.suggestions
                            AppCell {
                                required property var modelData
                                app: modelData
                                width:  grid.cellWidth
                                height: grid.cellHeight
                                onActivated: root.launch(modelData)
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Tokens.color.menuSeparator
                    }
                }

                // 7 sutunlu izgara (macOS 26.1)
                GridView {
                    id: grid
                    width: parent.width
                    height: parent.height - y
                    clip: true

                    cellWidth:  width / Tokens.size.appsColumns
                    cellHeight: Tokens.size.appsCellH
                    model: root.filtered

                    delegate: AppCell {
                        required property var modelData
                        app: modelData
                        width:  grid.cellWidth
                        height: grid.cellHeight
                        onActivated: root.launch(modelData)
                    }
                }
            }
        }
    }

    onOpenChanged: if (open) search.forceActiveFocus()
}
