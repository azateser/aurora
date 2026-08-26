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
    // Ekrana sigmayan menuler yukaridan tasiyordu; ust bosluk kadar
    // yer birakilip icerik kaydirilabilir hale getiriliyor.
    // Menu ekranin ustune kadar uzayabilir; dock penceresi kisa oldugu
    // icin parent yerine ekran yuksekligi kullanilir.
    readonly property real availH:
        (Quickshell.screens && Quickshell.screens.length > 0
           ? Quickshell.screens[0].height : 1080)
        - Tokens.space.sm * 2 - arrowH - Tokens.size.barHeight

    readonly property real panelH:
        Math.min(content.height + Tokens.size.menuPadY * 2, availH)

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
            strokeColor: Tokens.color.menuBorder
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

        // Sigmayan menu kaydirilabilir olur; kesilmez.
        Flickable {
            anchors.fill: parent
            anchors.topMargin: Tokens.size.menuPadY
            anchors.bottomMargin: Tokens.size.menuPadY
            contentHeight: content.height
            interactive: contentHeight > height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

        Column {
            id: content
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
                    readonly property bool isHeader: modelData.kind === "header"
                    readonly property bool clickable:
                        !isSep && !isHeader && modelData.enabled !== false

                    readonly property string shortcut: modelData.shortcut || ""
                    readonly property bool hasCheck: modelData.checked === true
                    readonly property bool hasWin:   modelData.window === true
                    // Figma bar menusu ikonlari SF Symbols karakteri
                    // olarak tasir (CSS'te 'ss15' ozelligiyle).
                    readonly property string symbol:  modelData.symbol || ""

                    readonly property real contentWidth:
                        isSep ? 0
                        : isHeader
                          ? Tokens.size.menuHeaderInset + label.implicitWidth
                            + Tokens.size.menuPadX
                          : ((modelData.window === true
                              || (modelData.symbol || "") !== "")
                               ? Tokens.size.menuLabelX
                               : Tokens.size.menuSymbolX)
                            + label.implicitWidth + Tokens.size.menuPadX
                            + (shortcut !== ""
                                 ? shortcutText.implicitWidth
                                   + Tokens.size.menuItemGap * 2 : 0)
                            + (modelData.submenu
                                 ? Tokens.size.menuChevronSize
                                   + Tokens.size.menuItemGap : 0)

                    width: content.width
                    height: isSep ? Tokens.size.menuSepGap
                          : isHeader ? Tokens.size.menuHeaderH
                          : Tokens.size.menuRowHeight

                    // Figma: 11px blok icinde ortali 1px cizgi, kenardan
                    // kenara (223/244 -> panel genisligi eksi govde padding)
                    Rectangle {
                        visible: row.isSep
                        anchors.verticalCenter: parent.verticalCenter
                        x: 0
                        width: parent.width
                        height: 1
                        color: Tokens.color.menuSeparator
                    }

                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.size.menuHiliteInset
                        anchors.rightMargin: Tokens.size.menuHiliteInset
                        radius: Tokens.size.menuRowRadius
                        color: Tokens.color.menuHilite
                        visible: row.clickable && ma.containsMouse
                    }

                    Image {
                        id: checkGlyph
                        x: Tokens.size.menuCheckX
                        anchors.verticalCenter: parent.verticalCenter
                        // Figma: check 10px/700
                        width:  Tokens.size.menuCheckSize
                        height: Tokens.size.menuCheckSize
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        sourceSize.width:  Tokens.size.menuGlyph * 4
                        sourceSize.height: Tokens.size.menuGlyph * 4
                        source: "file://" + Quickshell.shellDir
                                + "/../assets/glyphs/checkmark.png"
                        visible: row.hasCheck && !ma.containsMouse

                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: row.clickable
                                ? Tokens.color.menuLabel
                                : Tokens.color.menuDisabled
                        }
                    }

                    // Hover durumu ayri bir kopya: layer.effect'in rengi
                    // calisma aninda degistirmesi bu Qt surumunde
                    // guvenilir degil, bu yuzden iki sabit kopya.
                    Image {
                        visible: row.hasCheck && ma.containsMouse
                        x: checkGlyph.x
                        anchors.verticalCenter: parent.verticalCenter
                        width:  checkGlyph.width
                        height: checkGlyph.height
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        sourceSize.width:  Tokens.size.menuGlyph * 4
                        sourceSize.height: Tokens.size.menuGlyph * 4
                        // Glyph siyah pikseller iceriyor; colorization
                        // siyahi beyaza cevirmiyor, bu yuzden hazir beyaz
                        // kopya kullaniliyor.
                        source: "file://" + Quickshell.shellDir
                                + "/../assets/glyphs/checkmark-white.png"
                    }

                    // SF Symbols karakteri ile cizilen ikon.
                    Text {
                        x: Tokens.size.menuSymbolX
                        anchors.verticalCenter: parent.verticalCenter
                        width:  Tokens.size.menuSymbolW
                        horizontalAlignment: Text.AlignHCenter
                        text: row.symbol
                        visible: row.symbol !== ""
                        color: ma.containsMouse ? Tokens.color.menuHiliteText
                                                : Tokens.color.menuLabel
                        font {
                            family:    Tokens.font.family
                            pixelSize: Tokens.size.menuFontSize
                            // Figma CSS: sembol font-weight 510.
                            // Varsayilan 400 ile ikonlar cilız kaliyordu.
                            weight:    Font.Normal
                            variableAxes: ({ "wght": 510 })
                            features:  ({ "ss15": 1 })
                        }
                    }

                    Image {
                        id: winGlyph
                        x: Tokens.size.menuSymbolX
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
                        visible: row.hasWin && !ma.containsMouse

                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1.0
                            colorizationColor: row.clickable
                                ? Tokens.color.menuLabel
                                : Tokens.color.menuDisabled
                        }
                    }

                    Image {
                        visible: row.hasWin && ma.containsMouse
                        x: winGlyph.x
                        anchors.verticalCenter: parent.verticalCenter
                        width:  winGlyph.width
                        height: winGlyph.height
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        sourceSize.width:  Tokens.size.menuGlyph * 4
                        sourceSize.height: Tokens.size.menuGlyph * 4
                        source: "file://" + Quickshell.shellDir
                                + "/../assets/glyphs/macwindow-white.png"
                    }

                    Text {
                        id: label
                        visible: !row.isSep
                        x: row.isHeader
                             ? Tokens.size.menuHeaderInset
                             : (row.modelData.window === true
                                || row.symbol !== "")
                                 ? Tokens.size.menuLabelX
                                 : Tokens.size.menuSymbolX
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label || ""
                        elide: Text.ElideRight
                        color: row.isHeader ? Tokens.color.menuHeader
                             : !row.clickable ? Tokens.color.textTertiary
                             : ma.containsMouse ? Tokens.color.menuHiliteText
                             : Tokens.color.menuLabel
                        font {
                            family:    Tokens.font.pick(Tokens.size.menuFontSize)
                            pixelSize: Tokens.size.menuFontSize
                            letterSpacing: Tokens.font.tracking(Tokens.size.menuFontSize)
                            // Figma Headers: 13/700
                            weight:    row.isHeader ? Tokens.font.weightBold
                                                    : Tokens.font.weightRegular
                        }
                    }

                    // Figma _Shortcuts: 13/510, #bfbfbf, hover+key'de beyaz
                    Text {
                        id: shortcutText
                        visible: row.shortcut !== "" && !row.isHeader
                        anchors.right: parent.right
                        anchors.rightMargin: Tokens.size.menuPadX
                             + (row.modelData.submenu
                                  ? Tokens.size.menuChevronSize
                                    + Tokens.size.menuItemGap : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.shortcut
                        color: !row.clickable ? Tokens.color.menuDisabled
                             : ma.containsMouse ? Tokens.color.menuHiliteText
                             : Tokens.color.menuShortcut
                        font {
                            family:    Tokens.font.pick(Tokens.size.menuFontSize)
                            pixelSize: Tokens.size.menuFontSize
                            letterSpacing: Tokens.font.tracking(Tokens.size.menuFontSize)
                            // Figma CSS: 13px/510
                            weight:    Font.Normal
                            variableAxes: ({ "wght": 510 })
                        }
                    }

                    // Figma: chevron SF Symbols 13px/700
                    Text {
                        visible: !!row.modelData.submenu
                        anchors.right: parent.right
                        anchors.rightMargin: Tokens.size.menuPadX
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\u203A"
                        color: !row.clickable ? Tokens.color.menuDisabled
                             : ma.containsMouse ? Tokens.color.menuHiliteText
                             : Tokens.color.menuLabel
                        font {
                            family:    Tokens.font.pick(Tokens.size.menuChevronSize)
                            pixelSize: Tokens.size.menuChevronSize
                            weight:    Tokens.font.weightBold
                        }
                    }

                    // Devre disi satirlar da fare olayi almalidir: aksi halde
                    // ustlerine gelindiginde acik alt menu kapanmaz ve onceki
                    // satirin vurgusu takili kalir. Tiklama ayrica engellenir.
                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: !row.isSep
                        acceptedButtons: Qt.LeftButton

                        onEntered: {
                            if (row.clickable && row.modelData.submenu)
                                root.submenuRequested(row.modelData, row.y)
                            else
                                root.submenuDismissed()
                        }

                        onClicked: {
                            if (!row.clickable) return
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
}
