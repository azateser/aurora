import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Aurora.Design

Item {
    id: root

    property var model: []
    property real anchorX: 0
    property real anchorBottom: 0

    property bool flipX: false
    property bool flipY: false
    property real limitH: 0
    property bool open: false

    property bool showArrow: true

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
            origin.x: root.sideArrow
                        ? (root.flipX ? root.width : 0)
                        : root.ac
            origin.y: root.sideArrow
                        ? root.ac
                        : (root.flipY ? 0 : root.height)
            xScale: root.sc
            yScale: root.sc
        },
        Translate {
            x: root.sideArrow
                 ? (root.flipX ? 1 : -1) * (1 - root.t) * Tokens.size.menuRise
                 : 0
            y: root.sideArrow ? 0
                 : (root.flipY ? -1 : 1) * (1 - root.t) * Tokens.size.menuRise
        }
    ]

    readonly property real panelW:
        Math.max(Tokens.size.menuMinWidth,
                 content.maxWidth + Tokens.size.menuPadX * 2)
    readonly property real panelH:
        content.height + Tokens.size.menuPadY * 2

    readonly property bool sideArrow: root.vertEdge

    property bool vertEdge: false

    width:  panelW + (sideArrow ? arrowH : 0)
    height: panelH + (sideArrow ? 0 : arrowH)

    x: root.flipX ? anchorX - width : anchorX
    y: root.flipY
         ? anchorBottom
         : Math.max(Tokens.space.sm, anchorBottom - height)

    readonly property real gw:  panelW
    readonly property real gh:  panelH
    // Figma macOS 27: menu konteyner radius 12
    readonly property real gr:  Tokens.size.menuRadius
    readonly property real gah: arrowH
    readonly property real gaw: gah * 2.4
    readonly property real gar: Tokens.size.menuArrowRadius

    readonly property string arrowSide:
        !showArrow      ? "none"
      : root.sideArrow  ? (root.flipX ? "right" : "left")
      : (root.flipY ? "top" : "bottom")

    readonly property real bx: (arrowSide === "left") ? gah : 0
    readonly property real by: (arrowSide === "top")  ? gah : 0

    readonly property real ac: root.sideArrow
        ? by + Math.min(gh - gr - gaw / 2,
                Math.max(gr + gaw / 2, root.arrowAlong))
        : bx + Math.min(gw - gr - gaw / 2,
                Math.max(gr + gaw / 2, root.arrowAlong))

    property real arrowTarget: 0

    readonly property real arrowAlong: root.sideArrow
        ? root.arrowTarget - root.y
        : root.arrowTarget - root.x

    Shape {
        id: body
        anchors.fill: parent
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            blurMax: Tokens.size.menuShadowBlurMax
            shadowBlur: 1.0
            shadowVerticalOffset: Tokens.size.menuShadowY
            shadowOpacity: Tokens.size.menuShadowOpacity
            shadowColor: "#000000"
        }

        ShapePath {
            strokeWidth: 1
            strokeColor: Tokens.color.glassBorder
            fillColor: Tokens.color.menuBg
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap

            startX: root.bx + root.gr
            startY: root.by

            PathLine { x: root.bx + root.gw - root.gr; y: root.by }
            PathArc {
                x: root.bx + root.gw; y: root.by + root.gr
                radiusX: root.gr; radiusY: root.gr
            }

            PathLine {
                x: root.bx + root.gw
                y: root.arrowSide === "right" ? root.ac - root.gaw / 2
                                              : root.by + root.gh - root.gr
            }
            PathLine {
                x: root.arrowSide === "right"
                     ? root.bx + root.gw + root.gah - root.gar * 0.8
                     : root.bx + root.gw
                y: root.arrowSide === "right" ? root.ac - root.gar * 0.8
                                              : root.by + root.gh - root.gr
            }
            PathQuad {
                x: root.arrowSide === "right"
                     ? root.bx + root.gw + root.gah - root.gar * 0.8
                     : root.bx + root.gw
                y: root.arrowSide === "right" ? root.ac + root.gar * 0.8
                                              : root.by + root.gh - root.gr
                controlX: root.bx + root.gw + root.gah
                controlY: root.ac
            }
            PathLine {
                x: root.bx + root.gw
                y: root.arrowSide === "right" ? root.ac + root.gaw / 2
                                              : root.by + root.gh - root.gr
            }

            PathLine { x: root.bx + root.gw; y: root.by + root.gh - root.gr }
            PathArc {
                x: root.bx + root.gw - root.gr; y: root.by + root.gh
                radiusX: root.gr; radiusY: root.gr
            }

            PathLine {
                x: root.arrowSide === "bottom" ? root.ac + root.gaw / 2
                                               : root.bx + root.gr
                y: root.by + root.gh
            }
            PathLine {
                x: root.arrowSide === "bottom" ? root.ac + root.gar * 0.8
                                               : root.bx + root.gr
                y: root.arrowSide === "bottom"
                     ? root.by + root.gh + root.gah - root.gar * 0.8
                     : root.by + root.gh
            }
            PathQuad {
                x: root.arrowSide === "bottom" ? root.ac - root.gar * 0.8
                                               : root.bx + root.gr
                y: root.arrowSide === "bottom"
                     ? root.by + root.gh + root.gah - root.gar * 0.8
                     : root.by + root.gh
                controlX: root.ac
                controlY: root.by + root.gh + root.gah
            }
            PathLine {
                x: root.arrowSide === "bottom" ? root.ac - root.gaw / 2
                                               : root.bx + root.gr
                y: root.by + root.gh
            }

            PathLine { x: root.bx + root.gr; y: root.by + root.gh }
            PathArc {
                x: root.bx; y: root.by + root.gh - root.gr
                radiusX: root.gr; radiusY: root.gr
            }

            PathLine {
                x: root.bx
                y: root.arrowSide === "left" ? root.ac + root.gaw / 2
                                             : root.by + root.gr
            }
            PathLine {
                x: root.arrowSide === "left"
                     ? root.bx - root.gah + root.gar * 0.8 : root.bx
                y: root.arrowSide === "left" ? root.ac + root.gar * 0.8
                                             : root.by + root.gr
            }
            PathQuad {
                x: root.arrowSide === "left"
                     ? root.bx - root.gah + root.gar * 0.8 : root.bx
                y: root.arrowSide === "left" ? root.ac - root.gar * 0.8
                                             : root.by + root.gr
                controlX: root.bx - root.gah
                controlY: root.ac
            }
            PathLine {
                x: root.bx
                y: root.arrowSide === "left" ? root.ac - root.gaw / 2
                                             : root.by + root.gr
            }

            PathLine { x: root.bx; y: root.by + root.gr }
            PathArc {
                x: root.bx + root.gr; y: root.by
                radiusX: root.gr; radiusY: root.gr
            }

            PathLine {
                x: root.arrowSide === "top" ? root.ac - root.gaw / 2
                                            : root.bx + root.gr
                y: root.by
            }
            PathLine {
                x: root.arrowSide === "top" ? root.ac - root.gar * 0.8
                                            : root.bx + root.gr
                y: root.arrowSide === "top"
                     ? root.by - root.gah + root.gar * 0.8 : root.by
            }
            PathQuad {
                x: root.arrowSide === "top" ? root.ac + root.gar * 0.8
                                            : root.bx + root.gr
                y: root.arrowSide === "top"
                     ? root.by - root.gah + root.gar * 0.8 : root.by
                controlX: root.ac
                controlY: root.by - root.gah
            }
            PathLine {
                x: root.arrowSide === "top" ? root.ac + root.gaw / 2
                                            : root.bx + root.gr
                y: root.by
            }
        }
    }

    Item {
        id: panel
        width: root.panelW
        height: root.panelH

        x: root.bx
        y: root.by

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
                                + (modelData.window === true
                                     ? Tokens.size.menuGlyph + Tokens.size.menuItemGap : 0)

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

                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.size.menuHiliteInset
                        anchors.rightMargin: Tokens.size.menuHiliteInset
                        radius: Tokens.size.menuRowRadius
                        color: Tokens.color.accent
                        visible: row.clickable && ma.containsMouse
                    }

                    Image {
                        visible: row.modelData.checked === true
                        x: Tokens.size.menuPadX - 1
                        anchors.verticalCenter: parent.verticalCenter
                        width:  Tokens.size.menuGlyph
                        height: Tokens.size.menuGlyph
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        sourceSize.width:  Tokens.size.menuGlyph * 4
                        sourceSize.height: Tokens.size.menuGlyph * 4
                        source: "file://" + Quickshell.shellDir
                                + "/../assets/glyphs/checkmark.png"
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: ma.containsMouse
                                ? "#ffffff" : Tokens.color.text
                        }
                    }

                    Image {
                        id: winGlyph
                        visible: row.modelData.window === true
                        x: Tokens.size.menuPadX + 15
                        anchors.verticalCenter: parent.verticalCenter
                        width:  Tokens.size.menuGlyph
                        height: Tokens.size.menuGlyph
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        sourceSize.width:  Tokens.size.menuGlyph * 4
                        sourceSize.height: Tokens.size.menuGlyph * 4
                        source: "file://" + Quickshell.shellDir
                                + "/../assets/glyphs/macwindow.png"
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: ma.containsMouse
                                ? "#ffffff" : Tokens.color.text
                        }
                    }

                    Text {
                        id: label
                        visible: !row.isSep
                        x: Tokens.size.menuPadX + 18
                             + (row.modelData.window === true
                                  ? winGlyph.width + Tokens.size.menuItemGap : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label || ""
                        elide: Text.ElideRight
                        color: !row.clickable ? Tokens.color.textTertiary
                             : ma.containsMouse ? "white"
                             : Tokens.color.text
                        font {
                            family:    Tokens.font.pick(Tokens.size.menuFontSize)
                            pixelSize: Tokens.size.menuFontSize
                            letterSpacing: Tokens.font.tracking(Tokens.size.menuFontSize)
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
                            family:    Tokens.font.pick(Tokens.size.menuFontSize)
                            pixelSize: Tokens.size.menuFontSize
                            letterSpacing: Tokens.font.tracking(Tokens.size.menuFontSize)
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

                    TapHandler {
                        enabled: row.clickable
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        gesturePolicy: TapHandler.ReleaseWithinBounds
                        onTapped: {
                            if (row.modelData.submenu) return
                            root.triggered(row.modelData)
                        }
                    }
                }
            }
        }
    }
}
