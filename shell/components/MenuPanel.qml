import QtQuick
import QtQuick.Shapes
import Aurora.Design

// Tek seviyeli menü paneli. ContextMenu bunu iki kez kullanır
// (ana menü + alt menü); QML özyinelemeli bileşene izin vermediği
// için panel ayrı dosyada tutulur.
Item {
    id: root

    property var model: []
    property real anchorX: 0
    property real anchorBottom: 0
    property bool open: false

    // Alt menülerde ok gösterilmez
    property bool showArrow: true

    // Okun panel içindeki yatay konumu (-1 = ortala)
    property real arrowAt: -1
    readonly property real arrowH: showArrow ? Tokens.size.menuArrow : 0

    signal triggered(var entry)
    signal submenuRequested(var entry, real rowY)
    signal submenuDismissed()

    visible: opacity > 0.01
    opacity: open ? 1 : 0
    Behavior on opacity {
        NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
    }

    property real t: open ? 1 : 0
    Behavior on t {
        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
    }

    readonly property real sc:
        Tokens.size.menuShrink + (1 - Tokens.size.menuShrink) * t

    transform: [
        Scale {
            // Ölçek merkezi okun ucu: menü oradan büyüyüp küçülür,
            // ok animasyon boyunca ikonun üstünde sabit kalır.
            origin.x: root.gac
            origin.y: root.height
            xScale: root.sc
            yScale: root.sc
        },
        Translate { y: (1 - root.t) * Tokens.size.menuRise }
    ]

    readonly property real panelW:
        Math.max(Tokens.size.menuMinWidth,
                 content.maxWidth + Tokens.size.menuPadX * 2)
    readonly property real panelH:
        content.height + Tokens.size.menuPadY * 2

    width:  panelW
    height: panelH + arrowH

    // anchorX menünün sol kenarı
    x: anchorX
    y: anchorBottom - height

    // Geometri kök seviyede tutulur; ShapePath alt öğeleri parent
    // zincirinden okuyamıyor.
    readonly property real gw:  panelW
    readonly property real gh:  panelH
    readonly property real gr:  Tokens.radius.lg
    readonly property real gah: arrowH
    readonly property real gaw: gah * 2.2
    readonly property real gar: Tokens.size.menuArrowRadius
    // Ok her zaman panelin ortasında; panel de hedefin üstünde
    // ortalandığı için ok doğrudan ikonu gösterir (tooltip ile aynı).
    // Ok panelin sol kenarından sabit mesafede durur (macOS düzeni).
    readonly property real gac: Tokens.size.menuArrowX
    readonly property real gax: gac - gaw / 2

    // Panel ve ok tek yol olarak çizilir; ok köşeleri yuvarlatılır.
    Shape {
        anchors.fill: parent
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: 1
            strokeColor: Tokens.color.glassBorder
            fillColor: Tokens.color.menuBg
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap

            startX: root.gr; startY: 0

            PathLine { x: root.gw - root.gr; y: 0 }
            PathArc {
                x: root.gw; y: root.gr
                radiusX: root.gr; radiusY: root.gr
            }
            PathLine { x: root.gw; y: root.gh - root.gr }
            PathArc {
                x: root.gw - root.gr; y: root.gh
                radiusX: root.gr; radiusY: root.gr
            }

            // Ok: düz kenarlar, yalnızca uçta küçük yuvarlatma
            PathLine { x: root.gax + root.gaw; y: root.gh }
            PathLine {
                x: root.gac + root.gar * 0.8
                y: root.gh + root.gah - root.gar * 0.8
            }
            PathQuad {
                x: root.gac - root.gar * 0.8
                y: root.gh + root.gah - root.gar * 0.8
                controlX: root.gac
                controlY: root.gh + root.gah
            }
            PathLine { x: root.gax; y: root.gh }

            PathLine { x: root.gr; y: root.gh }
            PathArc {
                x: 0; y: root.gh - root.gr
                radiusX: root.gr; radiusY: root.gr
            }
            PathLine { x: 0; y: root.gr }
            PathArc {
                x: root.gr; y: 0
                radiusX: root.gr; radiusY: root.gr
            }
        }
    }

    Item {
        id: panel
        width: root.panelW
        height: root.panelH

        Column {
            id: content
            y: Tokens.size.menuPadY
            width: parent.width

            readonly property real maxWidth: {
                let m = 0
                for (let i = 0; i < rep.count; i++) {
                    const it = rep.itemAt(i)
                    if (it && it.contentWidth > m) m = it.contentWidth
                }
                return m
            }

            Repeater {
                id: rep
                model: root.model

                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index

                    readonly property bool isSep: modelData.kind === "separator"
                    readonly property bool clickable:
                        !isSep && modelData.enabled !== false

                    readonly property real contentWidth:
                        isSep ? 0
                              : label.implicitWidth + Tokens.size.menuPadX * 2
                                + (modelData.submenu ? 24 : 0) + 18

                    width: content.width
                    height: isSep ? Tokens.size.menuSepGap
                                  : Tokens.size.menuRowHeight

                    Rectangle {
                        visible: row.isSep
                        anchors.verticalCenter: parent.verticalCenter
                        x: Tokens.size.menuHiliteInset
                        width: parent.width - Tokens.size.menuHiliteInset * 2
                        height: 1
                        color: Tokens.color.menuSeparator
                    }

                    // Vurgu, panel kenarından menuHiliteInset kadar
                    // içeride durur; köşe yarıçapı da panelin dış
                    // yarıçapından o kadar küçüktür (eşmerkezli köşe).
                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.size.menuHiliteInset
                        anchors.rightMargin: Tokens.size.menuHiliteInset
                        radius: Tokens.radius.lg - Tokens.size.menuHiliteInset
                        color: Tokens.color.accent
                        visible: row.clickable && ma.containsMouse
                    }

                    Text {
                        visible: row.modelData.checked === true
                        x: Tokens.size.menuPadX - 2
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✓"
                        color: ma.containsMouse ? "white" : Tokens.color.text
                        font {
                            family: Tokens.font.family
                            pixelSize: Tokens.font.body
                        }
                    }

                    Text {
                        id: label
                        visible: !row.isSep
                        x: Tokens.size.menuPadX + 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label || ""
                        elide: Text.ElideRight
                        color: !row.clickable ? Tokens.color.textTertiary
                             : ma.containsMouse ? "white"
                             : Tokens.color.text
                        font {
                            family: Tokens.font.family
                            pixelSize: Tokens.font.body
                        }
                    }

                    Text {
                        visible: !!row.modelData.submenu
                        anchors.right: parent.right
                        anchors.rightMargin: Tokens.size.menuPadX
                        anchors.verticalCenter: parent.verticalCenter
                        text: "›"
                        color: ma.containsMouse ? "white"
                                                : Tokens.color.textSecondary
                        font {
                            family: Tokens.font.family
                            pixelSize: Tokens.font.title
                        }
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: row.clickable
                        acceptedButtons: Qt.LeftButton

                        onEntered: {
                            if (row.modelData.submenu)
                                root.submenuRequested(row.modelData, row.y)
                            else
                                root.submenuDismissed()
                        }

                        onClicked: {
                            if (row.modelData.submenu) return
                            root.triggered(row.modelData)
                        }
                    }
                }
            }
        }
    }
}
