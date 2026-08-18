pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool dark: false

    readonly property QtObject color: QtObject {
        readonly property color surface:        root.dark ? "#1c1c1e" : "#f2f2f7"
        readonly property color surfaceRaised:  root.dark ? "#2c2c2e" : "#ffffff"
        readonly property color surfaceOverlay: root.dark ? "#3a3a3c" : "#ffffff"

        readonly property color glass:       root.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.72)
                                                       : Qt.rgba(1.00, 1.00, 1.00, 0.26)
        readonly property color glassBorder: root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                       : Qt.rgba(1, 1, 1, 0.28)

        // Yönlü kenar ışığı: üstte parlak, altta gölge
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

        readonly property color accent:      "#0a84ff"
        readonly property color accentHover: "#409cff"

        readonly property color positive: "#30d158"
        readonly property color warning:  "#ffd60a"
        readonly property color negative: "#ff453a"

        readonly property color separator: Qt.rgba(root.color.text.r, root.color.text.g,
                                                   root.color.text.b, 0.12)

        // Tooltip
        readonly property color tipBg:     root.dark ? Qt.rgba(0.16, 0.16, 0.17, 0.96)
                                                     : Qt.rgba(1, 1, 1, 0.96)
        readonly property color tipBorder: root.dark ? Qt.rgba(1, 1, 1, 0.12)
                                                     : Qt.rgba(0, 0, 0, 0.10)

        // Bağlam menüsü
        readonly property color menuBg:        root.dark ? Qt.rgba(0.16, 0.16, 0.17, 0.72)
                                                         : Qt.rgba(1, 1, 1, 0.80)
        readonly property color menuBorder:    root.dark ? Qt.rgba(1, 1, 1, 0.12)
                                                         : Qt.rgba(0, 0, 0, 0.12)
        readonly property color menuSeparator: root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                         : Qt.rgba(0, 0, 0, 0.10)

        // Dock ikon kabı
        readonly property color tileTop:    root.dark ? "#3a3a3c" : "#ffffff"
        readonly property color tileBottom: root.dark ? "#2c2c2e" : "#ececec"
        readonly property color tileSheen:  root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                      : Qt.rgba(1, 1, 1, 0.30)
        readonly property color tileBorder: root.dark ? Qt.rgba(1, 1, 1, 0.10)
                                                      : Qt.rgba(1, 1, 1, 0.35)
        readonly property color tileShadow: root.dark ? Qt.rgba(0, 0, 0, 0.22)
                                                      : Qt.rgba(0, 0, 0, 0.08)

        // Dock ayırıcısı — ikonlardan uzun ve belirgin
        readonly property color separatorStrong: root.dark ? Qt.rgba(1, 1, 1, 0.30)
                                                           : Qt.rgba(0, 0, 0, 0.38)

        // İkona basılınca beliren koyu katman (macOS tıklama efekti)
        readonly property color iconPress: Qt.rgba(0, 0, 0, 0.50)

        readonly property color runningDot: root.dark ? "#e8ecf5" : "#01132f"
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
        readonly property string family:  "Inter"
        readonly property string mono:    "JetBrainsMono Nerd Font"

        readonly property int caption: 11
        readonly property int body:    13
        readonly property int title:   15
        readonly property int heading: 20
        readonly property int display: 28

        readonly property int weightRegular:  400
        readonly property int weightMedium:   500
        readonly property int weightSemibold: 600
    }

    readonly property QtObject motion: QtObject {
        readonly property var standard: ({ duration: 350, damping: 0.82, mass: 1.0 })
        readonly property var snappy:   ({ duration: 200, damping: 1.00, mass: 0.8 })
        readonly property var bouncy:   ({ duration: 500, damping: 0.62, mass: 1.0 })
        readonly property var gentle:   ({ duration: 600, damping: 0.90, mass: 1.4 })

    }

    readonly property QtObject shadow: QtObject {
        readonly property color tint: Qt.rgba(0, 0, 0, root.dark ? 0.55 : 0.18)

        readonly property int blurSm: 12
        readonly property int blurMd: 28
        readonly property int blurLg: 56
    }

    readonly property QtObject size: QtObject {
        readonly property int barHeight:    28

        readonly property int  dockIcon:       50
        readonly property int  dockIconMax:    93
        readonly property real dockIconRadius:  0.2364
        readonly property real dockIconInset:   0.72
        readonly property real dockMacIconScale: 1.22
        readonly property real dockPlateRadius: 0.5091
        readonly property int  dockPadding:    14   // yatay (sol/sağ)
        readonly property int  dockPadY:      15   // dikey (üst/alt), eşit
        readonly property int  dockGap:        16
        readonly property int  dockSplitGap:   18
        readonly property int  dockReach:      215
        readonly property real dockCurve:      1.15
        readonly property int  dockDot:        4
        readonly property int  dockDotGap:     6
        readonly property int  dockTileShadowSpread: 2
        readonly property int  dockTipGap:    12
        readonly property int  dockTipArrow:  6
        readonly property int  dockTipRise:   10
        readonly property int  dockTipGrace:  80
        readonly property real dockTipShrink: 0.70
        readonly property int  dockDotBand:    15   // = dockPadY

        // Bağlam menüsü
        readonly property int  menuMinWidth:  190
        readonly property int  menuRowHeight:  26
        readonly property int  menuPadX:       12
        readonly property int  menuPadY:        6
        readonly property int  menuSepGap:     11
        readonly property int  menuRise:       10
        readonly property real menuShrink:   0.70
        readonly property int  menuGap:        42
        readonly property int  menuArrow:       7
        readonly property real menuArrowRadius: 2.2
        readonly property int  menuHiliteInset: 5
        readonly property int  menuIconInset:  72
        readonly property int  menuSubOverlap:  4
        readonly property int  menuArrowX:     28
        readonly property int  menuSwapDelay:  90
        readonly property int  dockBounce:     14
        readonly property int  dockBounceTimeout: 20000
        readonly property int  dockBottomGap:  5
        readonly property int  dockHoverSlack: 28
        readonly property int  dockEnterLead:  18
        readonly property int  dockLiftHyst:   14
        readonly property real dockSwapTol:    0.25
        readonly property int  dockDragReach:  280
        readonly property real dockDragCurve:  0.9
        readonly property int  dockLiftRoom:   160
        readonly property int  dockDragThreshold: 6
        readonly property int  dockDragEject:  56
    }
}
