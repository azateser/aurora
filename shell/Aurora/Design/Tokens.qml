pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool dark: false

    readonly property bool hasSF: {
        const f = Qt.fontFamilies()
        return f.indexOf("SF Pro Text") >= 0 && f.indexOf("SF Pro Display") >= 0
    }

    readonly property QtObject color: QtObject {
        readonly property color surface:        root.dark ? "#1c1c1e" : "#f2f2f7"
        readonly property color surfaceRaised:  root.dark ? "#2c2c2e" : "#ffffff"
        readonly property color surfaceOverlay: root.dark ? "#3a3a3c" : "#ffffff"

        readonly property color glass:       root.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.72)
                                                       : Qt.rgba(1.00, 1.00, 1.00, 0.26)
        readonly property color glassBorder: root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                       : Qt.rgba(1, 1, 1, 0.28)

        readonly property color glassEdgeTop:    root.dark ? Qt.rgba(1, 1, 1, 0.22)
                                                           : Qt.rgba(1, 1, 1, 0.85)
        readonly property color glassEdgeMid:    root.dark ? Qt.rgba(1, 1, 1, 0.07)
                                                           : Qt.rgba(1, 1, 1, 0.35)
        readonly property color glassEdgeBottom: root.dark ? Qt.rgba(0, 0, 0, 0.18)
                                                           : Qt.rgba(0, 0, 0, 0.10)
        readonly property color glassSheen:      root.dark ? Qt.rgba(1, 1, 1, 0.14)
                                                           : Qt.rgba(1, 1, 1, 0.65)

        readonly property color text:          root.dark ? "#ffffff" : "#000000"
        readonly property color textSecondary: Qt.rgba(root.color.text.r, root.color.text.g,
                                                       root.color.text.b, 0.60)
        readonly property color textTertiary:  Qt.rgba(root.color.text.r, root.color.text.g,
                                                       root.color.text.b, 0.35)

        // Figma macOS 27 kiti
        readonly property color accent:      "#0088ff"
        readonly property color accentHover: "#409cff"
        readonly property color destructive: "#ff383c"

        readonly property color positive: "#30d158"
        readonly property color warning:  "#ffd60a"
        readonly property color negative: "#ff453a"

        readonly property color separator: Qt.rgba(root.color.text.r, root.color.text.g,
                                                   root.color.text.b, 0.12)

        // Figma: dark = siyah %50 + blur 60; light = #ececec %88 + blur.
        // Arkaplan blur'u olmadigi icin opaklik telafi ediliyor - aksi
        // halde tooltip duvar kagidinin uzerinde okunmuyor.
        readonly property color tipBg:     root.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.92)
                                                     : Qt.rgba(0.925, 0.925, 0.925, 0.95)
        readonly property color tipBorder: root.dark ? Qt.rgba(1, 1, 1, 0.15)
                                                     : Qt.rgba(1, 1, 1, 0.00)
        readonly property color tipText:   root.dark ? Qt.rgba(0.961, 0.961, 0.961, 1)
                                                     : Qt.rgba(0.102, 0.102, 0.102, 1)

        // Figma: menu bar metni light'ta siyah %85, dark'ta beyaz
        readonly property color barText:    root.dark ? Qt.rgba(1, 1, 1, 1.00)
                                                      : Qt.rgba(0, 0, 0, 0.85)
        readonly property color barSel:     root.dark ? Qt.rgba(1, 1, 1, 0.08)
                                                      : Qt.rgba(0, 0, 0, 0.08)

        readonly property color btnBg:      root.dark ? Qt.rgba(1, 1, 1, 0.08)
                                                      : Qt.rgba(0, 0, 0, 0.08)
        readonly property color btnText:    root.dark ? Qt.rgba(1, 1, 1, 0.85)
                                                      : Qt.rgba(0, 0, 0, 0.85)

        readonly property color menuBg:        root.dark ? Qt.rgba(0.16, 0.16, 0.17, 0.93)
                                                         : Qt.rgba(1, 1, 1, 0.95)
        readonly property color menuBorder:    root.dark ? Qt.rgba(1, 1, 1, 0.12)
                                                         : Qt.rgba(0, 0, 0, 0.12)
        readonly property color menuSeparator: root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                         : Qt.rgba(0, 0, 0, 0.10)

        readonly property color tileTop:    root.dark ? "#3a3a3c" : "#ffffff"
        readonly property color tileBottom: root.dark ? "#2c2c2e" : "#ececec"
        readonly property color tileSheen:  root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                      : Qt.rgba(1, 1, 1, 0.30)
        readonly property color tileBorder: root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                      : Qt.rgba(1, 1, 1, 0.35)
        readonly property color tileShadow: root.dark ? Qt.rgba(0, 0, 0, 0.22)
                                                      : Qt.rgba(0, 0, 0, 0.08)

        readonly property color separatorStrong: root.dark ? Qt.rgba(1, 1, 1, 0.30)
                                                           : Qt.rgba(0, 0, 0, 0.38)

        readonly property color iconPress: Qt.rgba(0, 0, 0, 0.70)

        readonly property color runningDot: root.dark ? "#e8ecf5" : "#01132f"

        readonly property color sliderTrack:      root.dark ? Qt.rgba(1, 1, 1, 0.16)
                                                            : Qt.rgba(0, 0, 0, 0.13)
        readonly property color sliderKnob:       root.dark ? "#68686c" : "#ffffff"
        readonly property color sliderKnobBorder: root.dark ? Qt.rgba(0, 0, 0, 0.36)
                                                            : Qt.rgba(0, 0, 0, 0.14)

        readonly property color setSidebar:    root.dark ? Qt.rgba(0.16, 0.16, 0.17, 0.92)
                                                         : Qt.rgba(0.96, 0.97, 0.99, 0.92)
        readonly property color setBody:       root.dark ? "#1e1e1e" : "#f2f2f7"
        readonly property color setCard:       root.dark ? "#2c2c2e" : "#ffffff"
        readonly property color setCardBorder: "transparent"
        readonly property color setRowHover:   root.dark ? Qt.rgba(1, 1, 1, 0.07)
                                                         : Qt.rgba(0, 0, 0, 0.05)
        readonly property color setRowActive:  "#0064e1"
        readonly property color setRowActiveOff: root.dark ? "#4a4a4c" : "#dcdcdc"

        readonly property color toggleOff:     root.dark ? "#48484a" : "#e4e4e6"
        readonly property color toggleKnob:    "#ffffff"
        readonly property color toggleKnobRim: Qt.rgba(0, 0, 0, 0.06)
        readonly property color popupBg:       root.dark ? "#48484a" : "#ffffff"
        readonly property color popupBorder:   root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                         : Qt.rgba(0, 0, 0, 0.10)
        readonly property color popupSheet:    root.dark ? "#2c2c2e" : "#ffffff"
        readonly property color popupBgHover:  root.dark ? "#545456" : "#f5f5f7"
        readonly property color popupBgActive: root.dark ? "#5a5a5c" : "#ececee"

        readonly property color trafficIdle:       root.dark ? "#4a4a4c" : "#dddddd"
        readonly property color trafficIdleBorder: root.dark ? Qt.rgba(1, 1, 1, 0.08)
                                                             : "#d1d0d2"

        readonly property color searchBg:     root.dark ? Qt.rgba(1, 1, 1, 0.07)
                                                        : Qt.rgba(0, 0, 0, 0.05)
        readonly property color searchBorder: root.dark ? Qt.rgba(1, 1, 1, 0.09)
                                                        : Qt.rgba(0, 0, 0, 0.09)

        readonly property color toolbarBg:     "transparent"
        readonly property color navGlyph:      root.dark ? Qt.rgba(1, 1, 1, 0.55)
                                                         : Qt.rgba(0, 0, 0, 0.45)
        readonly property color navGlyphOff:   root.dark ? Qt.rgba(1, 1, 1, 0.20)
                                                         : Qt.rgba(0, 0, 0, 0.18)
        readonly property color navPill:       root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                         : Qt.rgba(1, 1, 1, 0.92)
        readonly property color navPillBorder: root.dark ? Qt.rgba(1, 1, 1, 0.08)
                                                         : Qt.rgba(0, 0, 0, 0.06)
    }

    readonly property QtObject space: QtObject {
        readonly property int xs:  4
        readonly property int sm:  8
        readonly property int md:  12
        readonly property int lg:  16
        readonly property int xl:  24
        readonly property int xxl: 32
    }

    readonly property QtObject radius: QtObject {
        readonly property int sm:    6
        readonly property int md:   10
        readonly property int lg:   16
        readonly property int xl:   22
        readonly property int full: 9999
    }

    readonly property QtObject font: QtObject {
        readonly property string family:  root.hasSF ? "SF Pro Text" : "Inter"
        readonly property string display_: root.hasSF ? "SF Pro Display" : "Inter Display"
        readonly property string mono:    "JetBrainsMono Nerd Font"

        readonly property string text_:  root.font.family
        function pick(px) { return px >= 20 ? root.font.display_ : root.font.family }
        function tracking(px) {
            if (px <= 11) return 0.06
            if (px <= 13) return 0.00
            if (px <= 17) return -0.10
            if (px <= 22) return -0.26
            return -0.40
        }

        readonly property int caption: 11
        readonly property int body:    13
        readonly property int title:   17
        readonly property int heading: 20
        readonly property int display: 28

        readonly property int weightRegular:  400
        readonly property int weightMedium:   500
        readonly property int weightSemibold: 600
        readonly property int weightBold:     700
    }

    readonly property QtObject motion: QtObject {
        readonly property var standard: ({ duration: 350, damping: 0.82, mass: 1.0 })
        readonly property var snappy:   ({ duration: 200, damping: 1.00, mass: 0.8 })
        readonly property var bouncy:   ({ duration: 500, damping: 0.62, mass: 1.0 })
        readonly property var gentle:   ({ duration: 600, damping: 0.90, mass: 1.4 })

        readonly property int hover:  90
        readonly property int fade:  120
        readonly property int state: 150
        readonly property int slide: 180
    }

    readonly property QtObject shadow: QtObject {
        readonly property color tint: Qt.rgba(0, 0, 0, root.dark ? 0.55 : 0.18)

        readonly property int blurSm: 12
        readonly property int blurMd: 28
        readonly property int blurLg: 56
    }

    readonly property QtObject size: QtObject {
        // Figma macOS 27 menu bar: 34px, ic padding 10/5, item 24px yuksek,
        // radius 4, item ici padding 9, metin SF Pro 13/590 (app adi 860).
        readonly property int barHeight:      34
        readonly property int barPadH:        10
        readonly property int barPadV:         5
        readonly property int barItemH:       24
        readonly property int barItemRadius:   4
        readonly property int barItemPadH:     9
        readonly property int barItemGap:     10
        readonly property int barFontSize:    13
        readonly property int barTrailGap:     8

        readonly property int  dockIcon:       50
        readonly property int  dockIconMax:    93
        readonly property real dockIconRadius:  0.2364
        readonly property real dockIconInset:   0.72
        readonly property real dockMacIconScale: 1.22
        // Olculer macOS 27 Figma kitinden (36px ikon referansi) turetildi.
        // Plate: 1152x55, radius 15, padding 8, ikon araligi 9.
        readonly property real dockPlateRadius: 0.2727   // 15/55
        readonly property real dockPadYK:      1.3333    // 8/36 * sqrt(36)
        readonly property real dockGapK:       1.5000    // 9/36 * sqrt(36)
        readonly property real dockPadK:       1.3333    // 8/36 * sqrt(36)
        readonly property real dockSplitGapK:  1.8333    // 11/36 * sqrt(36)
        readonly property real dockReachIcons:    2.8000
        // Duz bolge 0: tepe tek noktadir. Genis duz bolge iki komsu ikonu
        // ayni anda maksimuma sokuyor; yavas harekette biri cikarken digeri
        // dusuyor ve "bir buyuyup bir kuculme" olusuyor.
        readonly property real dockFlatZone:      0.0000
        readonly property real dockCurve:         1.00
        readonly property real dockFallbackScale: 0.52
        // Figma: nokta 4px cap, ikondan 3px asagida (36px ikon icin)
        readonly property real dockDotK:       0.1111    // 4/36
        readonly property int  dockDot:        4
        readonly property real dockDotGapK:    0.0833    // 3/36
        readonly property int  dockDotGap:     3
        readonly property int  dockTileShadowSpread: 2
        // Figma tooltip: 49x18, metin SF Pro 11px/lh13 -> yatay 6, dikey 2.5
        readonly property int  tipPadH:       6
        readonly property real tipPadV:       3.5
        readonly property int  tipRadius:     4
        readonly property real tipBorderW:    0.6
        readonly property int  tipFontSize:   11
        readonly property int  tipLineHeight: 13
        readonly property int  dockTipGap:    12
        readonly property int  dockTipArrow:  6
        readonly property int  dockTipRise:   10
        readonly property int  dockTipGrace:  80
        readonly property real dockTipShrink: 0.70
        readonly property int  dockDotBand:    15

        readonly property int  menuMinWidth:  190
        // Figma macOS 27: item 24px, hover radius 8, sembol-etiket araligi 8,
        // metin SF Pro 13/510 lh 15.5, konteyner radius 12, dikey padding 5.
        // Figma buton: 24px yukseklik, radius 6, yatay padding 16,
        // metin SF Pro 13/510 lh 16. Bordered zemin siyah %8.
        readonly property int  btnHeight:      24
        readonly property int  btnRadius:       6
        readonly property int  btnPadH:        16
        readonly property int  btnFontSize:    13

        readonly property int  menuRowHeight:  24
        readonly property int  menuRowRadius:   8
        readonly property int  menuItemGap:     8
        readonly property int  menuRadius:     12
        readonly property int  menuFontSize:   13
        readonly property int  menuMaxRows:     9
        readonly property int  menuMaxWidth:  260
        readonly property int  menuSubWidth:  220
        readonly property int  menuPadX:       12
        readonly property int  menuPadY:        5
        readonly property int  menuSepGap:     11
        readonly property int  menuRise:       10
        readonly property real menuShrink:   0.70
        readonly property int  menuGap:        42
        readonly property int  menuSideGap:    58
        readonly property int  menuArrow:       7
        readonly property int  menuGlyph:      12
        readonly property real menuArrowRadius: 2.2
        readonly property int  menuHiliteInset: 5
        readonly property int  menuIconInset:  72
        readonly property int  menuSubOverlap:  4
        readonly property int  menuArrowX:     28
        readonly property int  menuSwapDelay:  90
        readonly property int  menuLeaveDelay: 2500
        readonly property int  menuShadowBlurMax:  40
        readonly property int  menuShadowY:         6
        readonly property real menuShadowOpacity: 0.26
        readonly property int  dockSinkMs:    700
        readonly property int  dockHideMs:    260
        readonly property int  dockHideDelay: 650
        readonly property int  dockRevealBand:  3
        readonly property int  dockRecentMax:   3
        readonly property int  dockBounce:     14
        readonly property int  dockBounceTimeout: 20000
        readonly property int  dockBottomGap:  5
        readonly property int  dockHoverSlack: 28
        readonly property int  dockEnterLead:  18
        readonly property int  dockLiftHyst:   14
        readonly property real dockSwapTol:    0.25
        readonly property int  dockLiftRoom:   160
        readonly property int  dockDragThreshold: 6
        readonly property int  dockDragEject:  56

        readonly property int setWindowW:     720
        readonly property int setWindowH:     520
        readonly property int setSidebarW:    224
        readonly property int setRowH:        38
        readonly property int setRowRadius:    7
        readonly property int setLabelWidth:  148
        readonly property int setCardRadius:   10
        readonly property int navPillH:        34
        readonly property int navPillW:        70
        readonly property int setIconBox:      30

        readonly property int trafficDot:     12
        readonly property int trafficGap:      8
        readonly property int trafficHoverPad: 10
        readonly property int trafficInset:   20
        readonly property int titleBarHeight: 52
        readonly property int searchHeight:   28
        readonly property int  windowRadius:            12

        readonly property int  sliderH:         22
        readonly property int  sliderTrackH:     4
        readonly property int  sliderKnob:      18
        readonly property int  checkBox:        14
        readonly property real checkRadius:    3.5
        readonly property int  checkH:          20
        readonly property int  searchGlass:     12
        readonly property int  navArrowBox:     18
        readonly property real hairline:       0.5
        readonly property int  setWindowMinH:  420

        readonly property int toggleW:      38
        readonly property int toggleH:      22
        readonly property int toggleInset:   2
        readonly property int popupH:       22
        readonly property int popupChevW:   16
        readonly property int popupRadius:   5
        readonly property int popupRowH:    22
        readonly property int popupCheck:   22
        readonly property int popupSheetRadius: 8
        readonly property int popupHiliteRadius: 5
        readonly property int rowH:         38
        readonly property int rowPadX:      16
        readonly property int  windowShadowBleed:       40
        readonly property int  windowShadowYOn:         18
        readonly property int  windowShadowYOff:         6
        readonly property real windowShadowOpacityOn:  0.28
        readonly property real windowShadowOpacityOff: 0.12
    }
}
