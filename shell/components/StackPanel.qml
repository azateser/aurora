import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Aurora.Design
import Aurora.Services

// Dock yigini (Downloads). macOS'ta ikona tiklaninca klasorun son
// ogeleri ikonun uzerinde izgara halinde acilir; disari tiklaninca
// kapanir. Figma kitinde bu ekran yok, olculer menu tokenlerinden
// turetildi.
// Kendi tam ekran katmani: dock penceresi yalnizca dock kalinligi
// kadar oldugu icin yigin onun uzerine tasamiyordu.
PanelWindow {
    id: root

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    visible: root.open || wrap.opacity > 0.01

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: -1

    property bool open: false
    property real anchorX: 0        // ikon merkezi (plate koordinati)
    property real anchorY: 0        // ikonun ust kenari
    // Kokte downloadFiles, alt klasorde o klasorun icerigi.
    readonly property var files: Apps.stackFiles

    signal fileActivated(string name)

    onOpenChanged: {
        if (!open) Apps.stackReset()
        else console.log("STK anchorX=" + anchorX.toFixed(0)
            + " anchorY=" + anchorY.toFixed(0)
            + " winH=" + height + " mode=" + mode
            + " n=" + shown.length + " fanStep=" + fanStep.toFixed(0)
            + " fanRoom=" + fanRoom.toFixed(0))
    }

    // macOS: Automatic az ogede fan, cokta grid secer.
    readonly property string mode: {
        const v = Settings.stackView
        if (v !== "automatic") return v
        return files.length <= Tokens.size.stackFanMax ? "fan" : "grid"
    }

    readonly property bool isList: mode === "list"

    // macOS: fan ~30 ogeden fazlasini gostermez, gerisi icin
    // "More in Finder" cikar.
    readonly property var shown:
        files.length > Tokens.size.stackMaxItems
          ? files.slice(0, Tokens.size.stackMaxItems) : files
    readonly property bool truncated:
        files.length > Tokens.size.stackMaxItems

    // Yayin sigmasi gereken dusey alan
    readonly property real fanRoom:
        anchorY - Tokens.size.barHeight
        - Tokens.size.stackGap - Tokens.size.stackFanIcon
        - Tokens.size.stackEdgeGap

    readonly property real fanStep: {
        const n = Math.max(1, shown.length - 1)
        return Math.min(Tokens.size.stackFanStep, fanRoom / n)
    }
    readonly property bool isFan:  mode === "fan"

    readonly property int columns:
        isList || isFan ? 1
        : Math.max(1, Math.min(Tokens.size.stackColumns, shown.length))
    readonly property int rows:
        Math.ceil(shown.length / columns)

    Item {
        id: wrap
        anchors.fill: parent
        opacity: root.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.open
            onClicked: root.open = false
        }

    // Fan: ogeler ikondan yukari yay cizerek dizilir.
        Repeater {
            model: root.isFan && root.open ? root.shown : []

            Item {
                required property string modelData
                required property int index

                readonly property real t:
                    root.shown.length > 1
                      ? index / (root.shown.length - 1) : 0

                width:  Tokens.size.stackFanIcon
                height: Tokens.size.stackFanIcon

                x: root.anchorX - width / 2
                 + Math.sin(t * Math.PI * 0.42) * Tokens.size.stackFanBow
                // Adim, mevcut yuksekliğe sigacak sekilde kisilir; sabit
                // adim uzun listede yayi ekranin ustune tasiriyordu.
                y: root.anchorY - Tokens.size.stackGap - height
                 - index * root.fanStep

                z: 5

                // macOS: ogeler ikondan sirayla firlar. Her oge kendi
                // gecikmesiyle acilir, kapanista ters sirada toplanir.
                opacity: root.open ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: Tokens.size.stackFanMs
                        easing.type: Easing.OutCubic
                    }
                }

                transform: Translate {
                    y: root.open ? 0 : index * Tokens.size.stackFanStep
                    Behavior on y {
                        NumberAnimation {
                            duration: Tokens.size.stackFanMs
                            easing.type: Easing.OutBack
                            easing.overshoot: 0.9
                        }
                    }
                }

                Image {
                    anchors.fill: parent
                    source: Apps.fileIconUrl(modelData)
                    sourceSize.width:  Tokens.size.stackFanIcon * 3
                    sourceSize.height: Tokens.size.stackFanIcon * 3
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true
                }

                Text {
                    anchors { left: parent.right
                              leftMargin: Tokens.size.stackIconGap
                              verticalCenter: parent.verticalCenter }
                    text: Apps.isFolder(modelData)
                            ? modelData.slice(0, -1) : modelData
                    color: Tokens.color.menuLabel
                    elide: Text.ElideMiddle
                    maximumLineCount: 1
                    width: Tokens.size.stackListW
                    font {
                        family: Tokens.font.pick(Tokens.size.stackFont)
                        pixelSize: Tokens.size.stackFont
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (Apps.openStackItem(modelData)) root.open = false
                }
            }
        }

        // Fan'in en ustunde klasoru acan oge (macOS davranisi)
        Item {
            visible: root.isFan && root.open
            width:  Tokens.size.stackListW
            height: Tokens.size.stackRowH
            z: 6

            readonly property int n: root.shown.length
            x: root.anchorX - Tokens.size.stackFanIcon / 2
             + Math.sin(Math.PI * 0.42) * Tokens.size.stackFanBow
            y: root.anchorY - Tokens.size.stackGap
             - Tokens.size.stackFanIcon
             - Math.max(0, n - 1) * root.fanStep
             - Tokens.size.stackRowH - Tokens.size.stackIconGap

            opacity: root.open ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: Tokens.size.stackFanMs }
            }

            Rectangle {
                anchors.fill: parent
                radius: Tokens.size.stackCellRadius
                color: fanOpenMouse.containsMouse ? Tokens.color.btnBg
                                                  : "transparent"
            }

            Text {
                anchors { left: parent.left
                          leftMargin: Tokens.size.stackIconGap
                          verticalCenter: parent.verticalCenter }
                text: root.truncated ? I18n.tr("stack.more") : I18n.tr("stack.open")
                color: Tokens.color.menuLabel
                font {
                    family: Tokens.font.pick(Tokens.size.stackFont)
                    pixelSize: Tokens.size.stackFont
                }
            }

            MouseArea {
                id: fanOpenMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { Apps.openDownloadsFolder(); root.open = false }
            }
        }

    Rectangle {
        id: panel

        width: root.isList
                 ? Tokens.size.stackListW + Tokens.size.stackPad * 2
                 : root.columns * Tokens.size.stackCell
                   + Tokens.size.stackPad * 2
        readonly property real wantH: (root.isList
            ? root.shown.length * Tokens.size.stackRowH
            : root.rows * Tokens.size.stackCell)
            + Tokens.size.stackPad * 2 + Tokens.size.stackRowH
            + (Apps.stackPath.length > 0 ? Tokens.size.stackRowH : 0)

        // Ekrana sigmayan liste kaydirilabilir olur, tasmaz.
        readonly property real maxH:
            root.anchorY - Tokens.size.barHeight
            - Tokens.size.stackGap - Tokens.size.stackEdgeGap * 2

        height: Math.min(wantH, maxH)

        // Fan: ogeler yay cizerek yukari dizilir, panel gorunmez.
        visible: !root.isFan
        color: root.isFan ? "transparent" : Tokens.color.menuBg
        border.width: root.isFan ? 0 : 1

        // Ikonun uzerinde ortali; ekran disina tasmasin.
        x: Math.max(Tokens.size.stackEdgeGap,
             Math.min(root.width - width - Tokens.size.stackEdgeGap,
                      root.anchorX - width / 2))
        // Ekranin ustune tasmasin: menu barinin altinda durur.
        y: Math.max(Tokens.size.barHeight + Tokens.size.stackEdgeGap,
                    root.anchorY - height - Tokens.size.stackGap)

        radius: Tokens.size.stackRadius
        border.color: Tokens.color.menuBorder

        transformOrigin: Item.Bottom
        scale: root.open ? 1.0 : 0.86
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.size.stackFanMs
                easing.type: Easing.OutBack
                easing.overshoot: 0.7
            }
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

        // macOS: her gorunumun altinda klasoru acan satir bulunur.
        Rectangle {
            id: openRow
            visible: !root.isFan
            anchors { left: parent.left; right: parent.right
                      bottom: parent.bottom
                      margins: Tokens.size.stackPad / 2 }
            height: Tokens.size.stackRowH
            radius: Tokens.size.stackCellRadius
            color: openMouse.containsMouse ? Tokens.color.btnBg
                                           : "transparent"

            Text {
                anchors.centerIn: parent
                text: root.truncated ? I18n.tr("stack.more") : I18n.tr("stack.open")
                color: Tokens.color.menuLabel
                font {
                    family: Tokens.font.pick(Tokens.size.stackFont)
                    pixelSize: Tokens.size.stackFont
                }
            }

            MouseArea {
                id: openMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { Apps.openDownloadsFolder(); root.open = false }
            }
        }

        // macOS: alt klasordeyken sola bakan geri oku ve klasor adi
        Item {
            id: navRow
            visible: !root.isFan && Apps.stackPath.length > 0
            anchors { left: parent.left; right: parent.right
                      top: parent.top
                      margins: Tokens.size.stackPad / 2 }
            height: visible ? Tokens.size.stackRowH : 0

            Rectangle {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                width: Tokens.size.stackRowH
                height: Tokens.size.stackRowH
                radius: Tokens.size.stackCellRadius
                color: backMouse.containsMouse ? Tokens.color.btnBg
                                               : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "\u2039"
                    color: Tokens.color.menuLabel
                    font {
                        family: Tokens.font.pick(Tokens.size.stackFont)
                        pixelSize: Tokens.size.stackFont
                        weight: Tokens.font.weightBold
                    }
                }

                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Apps.stackBack()
                }
            }

            Text {
                anchors.centerIn: parent
                text: Apps.stackTitle
                color: Tokens.color.menuLabel
                elide: Text.ElideMiddle
                font {
                    family: Tokens.font.pick(Tokens.size.stackFont)
                    pixelSize: Tokens.size.stackFont
                    weight: Tokens.font.weightSemibold
                }
            }
        }

        Flickable {
            anchors.fill: parent
            anchors.margins: Tokens.size.stackPad
            anchors.topMargin: Tokens.size.stackPad + navRow.height
            anchors.bottomMargin: Tokens.size.stackPad
                                + Tokens.size.stackRowH
            contentHeight: panel.wantH - Tokens.size.stackPad * 2
            interactive: contentHeight > height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

        // Liste gorunumu: tek sutun, kucuk ikon + tam ad
        Column {
            visible: root.isList
            anchors.horizontalCenter: parent.horizontalCenter

            Repeater {
                model: root.isList ? root.shown : []

                Item {
                    required property string modelData

                    width:  Tokens.size.stackListW
                    height: Tokens.size.stackRowH

                    Rectangle {
                        anchors.fill: parent
                        radius: Tokens.size.stackCellRadius
                        color: rowMouse.containsMouse ? Tokens.color.btnBg
                                                      : "transparent"
                    }

                    Image {
                        id: rowIcon
                        anchors { left: parent.left
                                  leftMargin: Tokens.size.stackIconGap
                                  verticalCenter: parent.verticalCenter }
                        width:  Tokens.size.stackListIcon
                        height: Tokens.size.stackListIcon
                        source: Apps.fileIconUrl(modelData)
                        sourceSize.width:  Tokens.size.stackListIcon * 3
                        sourceSize.height: Tokens.size.stackListIcon * 3
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }

                    Text {
                        anchors { left: rowIcon.right
                                  leftMargin: Tokens.size.stackIconGap
                                  right: parent.right
                                  rightMargin: Tokens.size.stackIconGap
                                  verticalCenter: parent.verticalCenter }
                        text: Apps.isFolder(modelData)
                                ? modelData.slice(0, -1) : modelData
                        color: Tokens.color.menuLabel
                        elide: Text.ElideMiddle
                        maximumLineCount: 1
                        font {
                            family: Tokens.font.pick(Tokens.size.stackFont)
                            pixelSize: Tokens.size.stackFont
                        }
                    }

                    // macOS: alt klasorlerde saga bakan ucgen
                    Text {
                        visible: Apps.isFolder(modelData)
                        anchors { right: parent.right
                                  rightMargin: Tokens.size.stackIconGap
                                  verticalCenter: parent.verticalCenter }
                        text: "\u203A"
                        color: Tokens.color.menuLabel
                        font {
                            family: Tokens.font.pick(Tokens.size.stackFont)
                            pixelSize: Tokens.size.stackFont
                            weight: Tokens.font.weightBold
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (Apps.openStackItem(modelData)) root.open = false
                    }
                }
            }
        }

        Grid {
            visible: !root.isList
            anchors.horizontalCenter: parent.horizontalCenter
            columns: root.columns

            Repeater {
                model: root.isList ? [] : root.shown

                Item {
                    required property string modelData

                    width:  Tokens.size.stackCell
                    height: Tokens.size.stackCell

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: Tokens.size.stackCellInset
                        radius: Tokens.size.stackCellRadius
                        color: fileMouse.containsMouse ? Tokens.color.btnBg
                                                       : "transparent"
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: Tokens.size.stackIconGap

                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width:  Tokens.size.stackIcon
                            height: Tokens.size.stackIcon
                            source: Apps.fileIconUrl(modelData)
                            sourceSize.width:  Tokens.size.stackIcon * 3
                            sourceSize.height: Tokens.size.stackIcon * 3
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Tokens.size.stackCell
                                 - Tokens.size.stackCellInset * 2
                            horizontalAlignment: Text.AlignHCenter
                            // Tek satir, sigmayan uc nokta ile kesilir.
                            text: Apps.isFolder(modelData)
                                    ? modelData.slice(0, -1) : modelData
                            color: Tokens.color.menuLabel
                            elide: Text.ElideMiddle
                            maximumLineCount: 1
                            font {
                                family: Tokens.font.pick(Tokens.size.stackFont)
                                pixelSize: Tokens.size.stackFont
                            }
                        }
                    }

                    MouseArea {
                        id: fileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (Apps.openStackItem(modelData)) root.open = false
                    }
                }
            }
        }
    }
        }
    }
}
