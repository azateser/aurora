import QtQuick
import Aurora.Design
import Aurora.Controls
import Aurora.Services

Flickable {
    id: root

    property Item overlay: null

    contentWidth: width
    contentHeight: body.implicitHeight + Tokens.space.xl
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: body
        anchors {
            left: parent.left;   leftMargin:  Tokens.space.xl
            right: parent.right; rightMargin: Tokens.space.xl
            top: parent.top
        }
        spacing: Tokens.space.lg

        Text {
            topPadding: 0
            bottomPadding: -Tokens.space.sm
            text: "Dock"
            color: Tokens.color.text
            font {
                family:    Tokens.font.pick(Tokens.font.body)
                pixelSize: Tokens.font.body
                letterSpacing: Tokens.font.tracking(Tokens.font.body)
                weight:    Tokens.font.weightBold
            }
        }

        SettingGroup {
            width: parent.width

            Row {
                width: parent.width
                spacing: Tokens.space.xl

                Column {
                    width: (parent.width - Tokens.space.xl) / 2
                    spacing: Tokens.space.sm

                    Text {
                        text: "Boyut"
                        color: Tokens.color.text
                        font {
                            family:    Tokens.font.pick(Tokens.font.body)
                            pixelSize: Tokens.font.body
                            letterSpacing: Tokens.font.tracking(Tokens.font.body)
                        }
                    }

                    AuroraSlider {
                        width: parent.width
                        from: 32
                        to:   96
                        value: Settings.dockSize
                        onMoved: v => Settings.dockSize = Math.round(v)
                    }

                    Item {
                        width: parent.width
                        height: minLabel.height

                        Text {
                            id: minLabel
                            text: "Küçük"
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                        Text {
                            anchors.right: parent.right
                            text: "Büyük"
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                    }
                }

                Column {
                    width: (parent.width - Tokens.space.xl) / 2
                    spacing: Tokens.space.sm

                    Text {
                        text: "Büyütme"
                        color: Tokens.color.text
                        font {
                            family:    Tokens.font.pick(Tokens.font.body)
                            pixelSize: Tokens.font.body
                            letterSpacing: Tokens.font.tracking(Tokens.font.body)
                        }
                    }

                    AuroraSlider {
                        width: parent.width
                        from: 0
                        to:   256
                        value: Settings.dockMagnifyOn ? Settings.dockMagnify : 0
                        onMoved: v => {
                            const n = Math.round(v)
                            if (n <= Settings.dockSize) {
                                Settings.dockMagnifyOn = false
                            } else {
                                Settings.dockMagnifyOn = true
                                Settings.dockMagnify = n
                            }
                        }
                    }

                    Item {
                        width: parent.width
                        height: offLabel.height

                        Text {
                            id: offLabel
                            text: "Kapalı"
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                        Text {
                            x: offLabel.width + Tokens.space.sm
                            text: "Küçük"
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                        Text {
                            anchors.right: parent.right
                            text: "Büyük"
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                    }
                }
            }
        }

        SettingGroup {
            width: parent.width

            ListRow {
                width: parent.width
                label: "Ekrandaki dock konumu"

                AuroraPopup {
                    overlay: root.overlay
                    readonly property var keys: ["left", "bottom", "right", "top"]
                    options: ["Solda", "Altta", "Sağda", "Üstte"]
                    current: Math.max(0, keys.indexOf(Settings.dockEdge))
                    onPicked: i => Settings.dockEdge = keys[i]
                }
            }

            ListRow {
                width: parent.width
                label: "Küçültme animasyonu"
                showSeparator: false

                AuroraPopup {
                    overlay: root.overlay
                    readonly property var keys: ["genie", "scale", "squash"]
                    options: ["Cin Etkisi", "Ölçekle", "Ezme"]
                    current: Math.max(0, keys.indexOf(Settings.minimizeFx))
                    onPicked: i => Settings.minimizeFx = keys[i]
                }
            }
        }
    }
}
