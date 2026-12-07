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
            text: I18n.tr("settings.dock")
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
                        text: I18n.tr("settings.size")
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
                            text: I18n.tr("settings.small")
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                        Text {
                            anchors.right: parent.right
                            text: I18n.tr("settings.large")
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
                        text: I18n.tr("settings.magnification")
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
                            text: I18n.tr("settings.off")
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                        Text {
                            x: offLabel.width + Tokens.space.sm
                            text: I18n.tr("settings.small")
                            color: Tokens.color.textSecondary
                            font {
                                family:    Tokens.font.pick(Tokens.font.caption)
                                pixelSize: Tokens.font.caption
                                letterSpacing: Tokens.font.tracking(Tokens.font.caption)
                            }
                        }
                        Text {
                            anchors.right: parent.right
                            text: I18n.tr("settings.large")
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
                label: I18n.tr("settings.position")

                AuroraPopup {
                    overlay: root.overlay
                    readonly property var keys: ["left", "bottom", "right", "top"]
                    options: [I18n.tr("settings.left"), I18n.tr("settings.bottom"), I18n.tr("settings.right"), I18n.tr("settings.top")]
                    current: Math.max(0, keys.indexOf(Settings.dockEdge))
                    onPicked: i => Settings.dockEdge = keys[i]
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.minimizeUsing")

                AuroraPopup {
                    overlay: root.overlay
                    readonly property var keys: ["genie", "scale", "squash"]
                    options: [I18n.tr("settings.genie"), I18n.tr("settings.scale"), I18n.tr("settings.squash")]
                    current: Math.max(0, keys.indexOf(Settings.minimizeFx))
                    onPicked: i => Settings.minimizeFx = keys[i]
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.doubleClick")

                AuroraPopup {
                    overlay: root.overlay
                    readonly property var keys:
                        ["Maximize", "Minimize", "Shade", "Nothing"]
                    options: [I18n.tr("settings.zoom"), I18n.tr("settings.minimize"), I18n.tr("settings.shade"), I18n.tr("settings.nothing")]
                    current: Math.max(0, keys.indexOf(Settings.titleDblClick))
                    onPicked: i => Settings.titleDblClick = keys[i]
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.minToIcon")

                AuroraToggle {
                    checked: Settings.minToIcon
                    onToggled: v => Settings.minToIcon = v
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.autoHide")

                AuroraToggle {
                    checked: Settings.autoHide
                    onToggled: v => Settings.autoHide = v
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.bounce")

                AuroraToggle {
                    checked: Settings.bounceOnOpen
                    onToggled: v => Settings.bounceOnOpen = v
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.indicators")

                AuroraToggle {
                    checked: Settings.showDots
                    onToggled: v => Settings.showDots = v
                }
            }

            ListRow {
                width: parent.width
                label: I18n.tr("settings.recent")
                showSeparator: false

                AuroraToggle {
                    checked: Settings.showRecent
                    onToggled: v => Settings.showRecent = v
                }
            }
        }
    }
}
