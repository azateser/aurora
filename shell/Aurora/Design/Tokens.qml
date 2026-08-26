pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool dark: false

    // Arayuz olcegi. macOS'ta ayar yoktur; sistem ekrana gore kendi
    // secer. Aurora da ayni sekilde davranir: Qt zaten devicePixelRatio
    // ile olcekler, buradaki carpan yalnizca ekranin FIZIKSEL yogunlugu
    // Figma referansindan (110 dpi, tipik 27" 1440p) saptiginda devreye
    // girer - boylece arayuz her ekranda ayni fiziksel boyutta gorunur.
    property real uiScale: 1.0

    // Figma kitinin referans ekrani: frame 1512x982 mantiksal, 3024x1964
    // fiziksel -> MacBook Pro 14", 2x Retina. Mantiksal yogunluk 127 dpi
    // (fiziksel 254). Kitteki tum px degerleri bu ekrana gore.
    readonly property real refDpi: 127

    // Bir ekranda arayuzun Figma'daki FIZIKSEL boyutta gorunmesi icin
    // gereken carpan. Ekran seyrekse (dusuk dpi) buyutur, yogunsa kucultur.
    function scaleFor(screen) {
        if (!screen) return 1.0
        // Mantiksal yogunluk: compositor olcegi uygulanmis hali.
        const dpi = screen.logicalPixelDensity * 25.4
        if (!(dpi > 0)) return 1.0
        // Okunabilirlik icin sinirla; ceyrek adimlara yuvarla ki
        // yarim piksel kaymasi olmasin.
        const raw = Math.max(0.75, Math.min(2.0, root.refDpi / dpi))
        return Math.round(raw * 4) / 4
    }

    // Bir tasarim px'ini ekran px'ine cevirir. Yarim piksel kaymalarini
    // onlemek icin tam sayiya yuvarlanir.
    function px(v) { return Math.round(v * root.uiScale) }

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
        // Figma dock zemini uc katman:
        //   #454545@0.5 LUMINOSITY + #1a1a1a@0.1 LINEAR_BURN + #ffffff@0.08 LIGHTEN
        // Qt'de blend mode yok; bu uc katmanin duz karsiligi asagida.
        // Ust ic isik ve alt ic golge cami taklit eder.
        readonly property color dockPlate:    root.dark ? Qt.rgba(0.27, 0.27, 0.27, 0.55)
                                                        : Qt.rgba(0.30, 0.30, 0.30, 0.35)
        readonly property color dockPlateTop: Qt.rgba(1, 1, 1, 0.14)
        readonly property color dockPlateBot: Qt.rgba(0, 0, 0, 0.10)
        readonly property color dockPlateEdge: root.dark ? Qt.rgba(1, 1, 1, 0.12)
                                                         : Qt.rgba(1, 1, 1, 0.30)

        // Figma showcase'inden olculdu: koyu metin siyah alpha 224
        // (%88), acik metin duz beyaz. Aurora light'ta koyu metni
        // kullanir - okunurluk her duvar kagidinda garanti olsun diye
        // (Figma her iki duvar kagidinda da beyaz metin gosteriyor).
        // Figma CSS: color rgba(0, 0, 0, 0.85)
        readonly property color barText:    root.dark ? Qt.rgba(1, 1, 1, 1.00)
                                                      : Qt.rgba(0, 0, 0, 0.85)
        // Figma CSS "Selection": background rgba(0,0,0,0.08),
        // blend-mode plus-darker, backdrop blur 30. Aurora'da blur ve
        // blend yok; duz karsiligi bu alpha.
        readonly property color barSel:     root.dark ? Qt.rgba(1, 1, 1, 0.08)
                                                      : Qt.rgba(0, 0, 0, 0.08)

        readonly property color btnBg:      root.dark ? Qt.rgba(1, 1, 1, 0.08)
                                                      : Qt.rgba(0, 0, 0, 0.08)
        readonly property color btnText:    root.dark ? Qt.rgba(1, 1, 1, 0.85)
                                                      : Qt.rgba(0, 0, 0, 0.85)

        // Figma: #d9d9d9 @0.55 (LUMINOSITY) + #d9d9d9 @0.4 ustuste ->
        // duz karsiligi asagidaki. Blur olmadigi icin opaklik biraz yuksek.
        readonly property color menuBg:        root.dark ? Qt.rgba(0.15, 0.15, 0.16, 0.94)
                                                         : Qt.rgba(0.851, 0.851, 0.851, 0.94)
        // Figma: #dbdbdb 1px cevre aydinlatma (uc yonlu drop shadow)
        readonly property color menuBorder:    root.dark ? Qt.rgba(1, 1, 1, 0.14)
                                                         : Qt.rgba(0.859, 0.859, 0.859, 1)
        // Figma Separators: 1px, #e6e6e6, 11px blok icinde ortali
        // Figma CSS: #E6E6E6 + mix-blend-mode plus-darker. Blend
        // olmadigi icin duz #E6E6E6 menu zemininde neredeyse beyaz
        // kaliyor; plus-darker'in duz karsiligi asagidaki.
        readonly property color menuSeparator: root.dark ? Qt.rgba(1, 1, 1, 0.12)
                                                         : Qt.rgba(0, 0, 0, 0.11)

        // Figma Menu Items iki ayri hover state tanimlar:
        //   Hover        - fare ustunde, menu klavye odaginda degil: #e6e6e6
        //   Hover + Key  - menu aktif (tiklanarak acilmis): #0069f9
        // Aurora menuleri tiklanarak acildigi icin varsayilan Hover+Key.
        readonly property color menuHilite:     "#0069f9"
        readonly property color menuHiliteText: "#ffffff"

        // Fare ustunde ama menu pasifken (ileride klavye gezinmesi icin)
        readonly property color menuHoverIdle:     root.dark ? Qt.rgba(1, 1, 1, 0.13)
                                                             : "#e6e6e6"
        readonly property color menuHoverIdleText: root.dark ? "#ffffff" : "#1a1a1a"

        // Figma: etiket #1a1a1a, devre disi #bfbfbf, kisayol #bfbfbf
        readonly property color menuLabel:    root.dark ? "#ffffff" : "#1a1a1a"
        readonly property color menuDisabled: "#bfbfbf"
        // Figma CSS #BFBFBF der ama menu zemini de acik gri oldugu
        // icin ekranda okunmuyor; macOS'ta kisayollar etiketten yalnizca
        // bir tik soluktur.
        readonly property color menuShortcut: root.dark ? Qt.rgba(1, 1, 1, 0.45)
                                                        : Qt.rgba(0, 0, 0, 0.45)
        // Figma Headers: 13/700, #727272, padding 5/4, inset 20
        readonly property color menuHeader:   "#727272"

        // Figma Alert: zemin #ffffff @0.7 + blur, metin #000000 @0.85,
        // ikincil buton #e6e6e6
        readonly property color alertBg:     root.dark ? Qt.rgba(0.16, 0.16, 0.17, 0.92)
                                                       : Qt.rgba(1, 1, 1, 0.92)
        readonly property color alertBorder: root.dark ? Qt.rgba(1, 1, 1, 0.12)
                                                       : Qt.rgba(0, 0, 0, 0.08)
        readonly property color alertTitle:  root.dark ? Qt.rgba(1, 1, 1, 0.92)
                                                       : Qt.rgba(0, 0, 0, 0.85)
        readonly property color alertText:   root.dark ? Qt.rgba(1, 1, 1, 0.70)
                                                       : Qt.rgba(0, 0, 0, 0.65)
        readonly property color alertBtnBg:  root.dark ? Qt.rgba(1, 1, 1, 0.14)
                                                       : "#e6e6e6"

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
        readonly property int xs:  root.px(4)
        readonly property int sm:  root.px(8)
        readonly property int md:  root.px(12)
        readonly property int lg:  root.px(16)
        readonly property int xl:  root.px(24)
        readonly property int xxl: root.px(32)
    }

    readonly property QtObject radius: QtObject {
        readonly property int sm:    root.px(6)
        readonly property int md:   root.px(10)
        readonly property int lg:   root.px(16)
        readonly property int xl:   root.px(22)
        readonly property int full: 9999
    }

    readonly property QtObject font: QtObject {
        readonly property string family:  root.hasSF ? "SF Pro Text" : "Inter"
        // Figma CSS ailesi: 'SF Pro' (variable). TopBar variableAxes
        // ile opsz=17 (metin optigi) ve gercek wght degerini verir;
        // aksi halde Qt agirligi statige yuvarlar (590 -> 600) ve
        // ailenin varsayilan opsz 28'i metni dar cizer.
        readonly property string barFamily: root.hasSF ? "SF Pro" : "Inter"
        readonly property string display_: root.hasSF ? "SF Pro Display" : "Inter Display"
        readonly property string mono:    "JetBrainsMono Nerd Font"

        readonly property string text_:  root.font.family
        function pick(px) { return px >= 20 ? root.font.display_ : root.font.family }
        function tracking(px) {
            if (px <= 11) return 0.06
            // Figma CSS'inde menu bar metni icin letter-spacing yok.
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

        // Figma CSS'i uygulama adi icin 860 der ama Figma'nin KENDI
        // ciktisi o agirligi render etmiyor: PNG'de stem 1.71 tasarim
        // px olculuyor, 860 ise 2.38 veriyor. Referans CSS metni degil
        // Figma'nin gorunumu oldugu icin 700 kullaniliyor - stem 1.96
        // ile Figma'ya en yakin ve app adini menu ogelerinden ayiran
        // deger bu.
        readonly property int weightAppNameCss: 860
        readonly property int weightMenuBar:  590
        readonly property int weightAppName:  860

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
        // Figma macOS 27 menu bar (1512px masaustu frame'inden olculdu):
        // 34px yuksek, ic padding 10/5, item 24px, metin SF Pro 13
        // (cap-height 9.8 -> 13px), uygulama adi kalin.
        readonly property int barHeight:      root.px(34)
        // Figma CSS: padding 5px 20px 5px 10px -> sol 10, sag 20.
        readonly property int barPadL:        root.px(10)
        readonly property int barPadR:        root.px(20)
        readonly property int barPadV:         root.px(5)
        readonly property int barItemH:       root.px(24)
        // Figma CSS: border-radius 4px. Showcase'deki pill'ler yuvarlak
        // gorunuyordu ama o ayri bir ornek; gercek bar ogesi 4px.
        readonly property int barItemRadius:   root.px(4)
        // Figma CSS "Selection": h 25, left/right -4 (ogeden tasar),
        // radius 100 (kapsul), dikeyde 0.5px yukari.
        readonly property int  barSelH:        root.px(25)
        readonly property int  barSelBleed:     root.px(4)
        readonly property int  barSelRadius:  9999
        readonly property real barSelDy:       0.5 * root.uiScale
        // Figma CSS: her menu ogesi padding 4px 9px.
        readonly property int barItemPadH:     root.px(9)
        // Figma CSS: App Name ogesi padding 4px 9px 4px 11px - solu
        // 11, digerlerinde 9.
        readonly property int barAppPadL:      root.px(11)
        readonly property int barItemPadV:     root.px(4)
        readonly property int barItemGap:     root.px(10)
        // px() yuvarladigi icin 13*1.478=19.21 -> 19 oluyordu; %1'lik
        // bu kayip tum metinleri dar birakiyor. Tam deger kullaniliyor.
        // px() yuvarladigi icin 13*1.478=19.21 -> 19 oluyordu.
        readonly property real barFontSize:   13 * root.uiScale
        readonly property int barTrailGap:     root.px(8)

        // Sag durum ikonlari. SVG'ler Figma'dan disa aktarildi; her biri
        // kendi viewBox olcusunde cizilir - tek kutuya sigdirilmaz,
        // yoksa arama ve denetim %20 buyur.
        //
        // Figma CSS'inden: Wifi/Vector 16.5x12, Control Center/Union
        // 13.15x13.41, Spotlight etiketi 16x16. px() tam sayiya
        // yuvarladigi icin dogrudan carpiliyor.
        readonly property real barIconWifiW:    16.50 * root.uiScale
        readonly property real barIconWifiH:    12.00 * root.uiScale
        readonly property real barIconSearch:   16.00 * root.uiScale
        readonly property real barIconControlW: 13.15 * root.uiScale
        readonly property real barIconControlH: 13.41 * root.uiScale
        // Apple logosu. Figma CSS: 15x20 kutu, 16.3px glyph,
        // top: calc(50% - 20px/2 - 1.5px) -> 1.5px yukari kaydirilmis.
        readonly property real barIconAppleW:  15.00 * root.uiScale
        readonly property real barIconAppleH:  20.00 * root.uiScale
        readonly property real barIconAppleDy:  1.50 * root.uiScale
        // Figma CSS "Date and Time": padding 0 0 0 9px, gap 8px,
        // her iki etiket de 13.1px.
        readonly property int  barClockGap:    root.px(8)
        readonly property int  barClockPadL:   root.px(9)
        readonly property real barClockFont:  13.1 * root.uiScale

        readonly property int  dockIcon:       root.px(50)
        readonly property int  dockIconMax:    root.px(93)
        readonly property real dockIconRadius:  0.2364
        readonly property real dockIconInset:   0.72
        // Figma: ikon 36px, hucre 36px -> tasma yok. Onceki 1.22 degeri
        // kenar bosluklu ikonlar icindi; kit ikonlari kenardan kenara dolu.
        readonly property real dockMacIconScale: 1.00
        // Olculer macOS 27 Figma kitinden (36px ikon referansi).
        // Plate 1152x55, radius 15, padding 8, ikon araligi 9, ayrac 11.
        // Bosluklar ikon boyutuyla DOGRUSAL olcekler - sqrt kullanmak
        // buyuk ikonlarda boslugu Figma'nin %70'ine dusuruyordu.
        readonly property real dockPlateRadius: 0.2727   // 15/55
        readonly property real dockPadYK:      0.2222    //  8/36
        readonly property real dockGapK:       0.2500    //  9/36
        readonly property real dockPadK:       0.2222    //  8/36
        readonly property real dockSplitGapK:  0.3056    // 11/36
        readonly property real dockReachIcons:    2.8000
        // Duz bolge 0: tepe tek noktadir. Genis duz bolge iki komsu ikonu
        // ayni anda maksimuma sokuyor; yavas harekette biri cikarken digeri
        // dusuyor ve "bir buyuyup bir kuculme" olusuyor.
        readonly property real dockFlatZone:      0.0000
        readonly property real dockCurve:         1.00
        readonly property real dockFallbackScale: 0.52
        // Figma: nokta 4px cap, ikondan 3px asagida (36px ikon icin)
        readonly property real dockDotK:       0.1111    // 4/36
        readonly property int  dockDot:        root.px(5)
        readonly property real dockDotGapK:    0.0833    // 3/36
        readonly property int  dockDotGap:     root.px(7)
        readonly property int  dockTileShadowSpread: root.px(2)
        // Figma tooltip: 49x18, metin SF Pro 11px/lh13 -> yatay 6, dikey 2.5
        readonly property int  tipPadH:       root.px(6)
        readonly property real tipPadV:       root.px(3.5)
        readonly property int  tipRadius:     root.px(4)
        readonly property real tipBorderW:    root.px(0.6)
        readonly property int  tipFontSize:   root.px(11)
        readonly property int  tipLineHeight: root.px(13)
        readonly property int  dockTipGap:    root.px(12)
        readonly property int  dockTipArrow:  root.px(6)
        readonly property int  dockTipRise:   root.px(10)
        readonly property int  dockTipGrace:  80
        readonly property real dockTipShrink: 0.70
        readonly property int  dockDotBand:    root.px(15)

        readonly property int  menuMinWidth:  root.px(190)
        // Figma macOS 27: item 24px, hover radius 8, sembol-etiket araligi 8,
        // metin SF Pro 13/510 lh 15.5, konteyner radius 12, dikey padding 5.
        // Figma buton: 24px yukseklik, radius 6, yatay padding 16,
        // metin SF Pro 13/510 lh 16. Bordered zemin siyah %8.
        readonly property int  btnHeight:      root.px(24)
        readonly property int  btnRadius:       root.px(6)
        readonly property int  btnPadH:        root.px(16)
        readonly property int  btnFontSize:    root.px(13)

        readonly property int  menuRowHeight:  root.px(24)
        readonly property int  menuRowRadius:   root.px(8)
        readonly property int  menuItemGap:     root.px(8)
        readonly property int  menuRadius:     root.px(12)
        readonly property int  menuFontSize:   root.px(13)
        readonly property int  menuMaxRows:     9
        readonly property int  menuMaxWidth:  root.px(260)
        readonly property int  menuSubWidth:  root.px(220)
        readonly property int  menuPadX:       root.px(12)
        readonly property int  menuPadY:        root.px(5)
        readonly property int  menuSepGap:     root.px(11)
        readonly property int  menuRise:       root.px(10)
        readonly property real menuShrink:   0.70
        // Figma: bar menusu top 35 -> barin (34) 1px altindan acilir.
        readonly property int  barMenuGap:      root.px(1)
        readonly property int  menuGap:        root.px(42)
        readonly property int  menuSideGap:    root.px(58)
        readonly property int  menuArrow:       root.px(7)
        readonly property int  menuGlyph:      root.px(12)
        // Figma: chevron 13/700, check 10/700, sembol 18x16, kisayol 12x16
        readonly property int  menuChevronSize: root.px(13)
        // Figma satir yerlesimi (padL 12, gap 8):
        //   check    x=12  (4px alan, glyph 12px tasar)
        //   sembol   x=24  (12x24)
        //   etiket   x=44
        //   kisayol  sagdan, blok 25px
        // Figma bar menusu Item CSS'i: padding-left 12, sonra 4px'lik
        // Frame (check alani), gap 8, Symbol 12px, gap 8, Label.
        //   check   x=12  (12px genis, sola -6 tasar)
        //   sembol  x=16  (12x24)
        //   etiket  x=36
        readonly property int  menuCheckX:     root.px(12)
        readonly property int  menuSymbolX:    root.px(16)
        readonly property int  menuLabelX:     root.px(36)
        // Figma Headers 100x25: padT 5, padB 4, inset 20; metin 13/700
        // Figma Alert (Side-by-side): 260x152, radius 10, padding 16/20/16,
        // bolum araligi 14, ikon 64, baslik 13/700, aciklama 11/400,
        // buton 110x32 radius 100, buton araligi 8, golge (0,18,48) %25.
        // Applications paneli (macOS 26/27 Spotlight gorunumu).
        // Piksel olculeri yayimlanmadi; yalnizca sutun sayisi (7) kesin.
        // Geri kalani kitin menu/buton tokenlerinden turetildi.
        // Dock yigini (Downloads): ikonun uzerinde acilan izgara.
        readonly property int  stackColumns:     5
        readonly property int  stackCell:        root.px(84)
        readonly property int  stackCellInset:   root.px(4)
        readonly property int  stackCellRadius:  root.px(8)
        readonly property int  stackIcon:        root.px(40)
        readonly property int  stackIconGap:     root.px(5)
        readonly property int  stackFont:        root.px(10)
        readonly property int  stackPad:         root.px(10)
        readonly property int  stackRadius:      root.px(12)
        readonly property int  stackGap:         root.px(12)
        readonly property int  stackEdgeGap:     root.px(8)
        // Automatic: bu sayiya kadar fan, uzeri grid (macOS davranisi)
        readonly property int  stackFanMax:      6
        // macOS: yigin en fazla ~30 oge gosterir
        readonly property int  stackMaxItems:    30
        readonly property int  stackFanStep:     root.px(56)
        readonly property int  stackFanBow:      root.px(34)
        readonly property int  stackFanIcon:     root.px(40)
        readonly property int  stackFanMs:       220
        readonly property int  stackListW:       root.px(240)
        readonly property int  stackRowH:        root.px(26)
        readonly property int  stackListIcon:    root.px(18)

        readonly property int  appsColumns:      7
        readonly property int  appsPanelW:       root.px(760)
        readonly property int  appsPanelH:       root.px(520)
        readonly property int  appsRadius:       root.px(12)
        readonly property int  appsPad:          root.px(16)
        readonly property int  appsGap:          root.px(10)
        readonly property int  appsSearchH:      root.px(28)
        readonly property int  appsSearchFont:   root.px(15)
        readonly property int  appsSearchGlyph:  root.px(20)
        readonly property int  appsChipH:        root.px(24)
        readonly property int  appsChipGap:      root.px(6)
        readonly property int  appsChipPad:      root.px(10)
        readonly property int  appsChipFont:     root.px(12)
        readonly property int  appsCellH:        root.px(96)
        readonly property int  appsCellInset:    root.px(4)
        readonly property int  appsCellRadius:   root.px(8)
        readonly property int  appsIcon:         root.px(48)
        readonly property int  appsIconGap:      root.px(6)
        readonly property int  appsLabelFont:    root.px(11)

        readonly property int  alertWidth:       root.px(260)
        readonly property int  alertRadius:      root.px(10)
        readonly property int  alertPadH:        root.px(16)
        readonly property int  alertPadT:        root.px(20)
        readonly property int  alertPadB:        root.px(16)
        readonly property int  alertGap:         root.px(14)
        readonly property int  alertTextGap:     root.px(10)
        readonly property int  alertIcon:        root.px(64)
        readonly property int  alertTitleSize:   root.px(13)
        readonly property int  alertTextSize:    root.px(11)
        readonly property int  alertBtnH:        root.px(32)
        readonly property int  alertBtnGap:      root.px(8)
        readonly property int  alertBtnFont:     root.px(13)
        readonly property int  alertShadowBlur:  root.px(48)
        readonly property int  alertShadowY:     root.px(18)
        readonly property real alertShadowOpacity: 0.25

        readonly property int  menuHeaderH:      root.px(25)
        readonly property int  menuHeaderPadT:   root.px(5)
        readonly property int  menuHeaderPadB:   root.px(4)
        readonly property int  menuHeaderInset:  root.px(12)
        // Figma _Shortcuts: her tus 12x16, aralik 1
        readonly property int  menuShortcutW:    root.px(12)
        readonly property int  menuShortcutGap:  root.px(1)
        readonly property int  menuCheckSize:   root.px(12)   // CSS: 12x16, 10px/700
        readonly property int  menuSymbolW:     root.px(12)   // CSS: Symbol 12x24
        readonly property real menuArrowRadius: 2.2
        readonly property int  menuHiliteInset: root.px(4)
        readonly property int  menuIconInset:  72
        readonly property int  menuSubOverlap:  root.px(4)
        readonly property int  menuArrowX:     root.px(28)
        readonly property int  menuSwapDelay:  90
        readonly property int  menuLeaveDelay: 2500
        readonly property int  menuShadowBlurMax:  root.px(48)
        readonly property int  menuShadowY:         root.px(8)
        readonly property real menuShadowOpacity: 0.25
        readonly property int  dockSinkMs:    700
        readonly property int  dockHideMs:    260
        readonly property int  dockHideDelay: 650
        readonly property int  dockRevealBand:  root.px(3)
        readonly property int  dockRecentMax:   root.px(3)
        readonly property int  dockBounce:     root.px(14)
        readonly property int  dockBounceTimeout: root.px(20000)
        readonly property int  dockBottomGap:  root.px(5)
        readonly property int  dockHoverSlack: root.px(28)
        readonly property int  dockEnterLead:  root.px(18)
        readonly property int  dockLiftHyst:   root.px(14)
        readonly property real dockSwapTol:    root.px(0.25)
        readonly property int  dockLiftRoom:   root.px(160)
        readonly property int  dockDragThreshold: root.px(6)
        readonly property int  dockDragEject:  root.px(56)

        readonly property int setWindowW:     root.px(720)
        readonly property int setWindowH:     root.px(520)
        readonly property int setSidebarW:    root.px(224)
        readonly property int setRowH:        root.px(38)
        readonly property int setRowRadius:    7
        readonly property int setLabelWidth:  root.px(148)
        readonly property int setCardRadius:   10
        readonly property int navPillH:        root.px(34)
        readonly property int navPillW:        root.px(70)
        readonly property int setIconBox:      root.px(30)

        readonly property int trafficDot:     root.px(12)
        readonly property int trafficGap:      root.px(8)
        readonly property int trafficHoverPad: root.px(10)
        readonly property int trafficInset:   20
        readonly property int titleBarHeight: root.px(52)
        readonly property int searchHeight:   root.px(28)
        readonly property int  windowRadius:            12

        readonly property int  sliderH:         root.px(22)
        readonly property int  sliderTrackH:     root.px(4)
        readonly property int  sliderKnob:      root.px(18)
        readonly property int  checkBox:        root.px(14)
        readonly property real checkRadius:    3.5
        readonly property int  checkH:          root.px(20)
        readonly property int  searchGlass:     root.px(12)
        readonly property int  navArrowBox:     root.px(18)
        readonly property real hairline:       root.px(0.5)
        readonly property int  setWindowMinH:  root.px(420)

        readonly property int toggleW:      root.px(38)
        readonly property int toggleH:      root.px(22)
        readonly property int toggleInset:   2
        readonly property int popupH:       root.px(22)
        readonly property int popupChevW:   root.px(16)
        readonly property int popupRadius:   5
        readonly property int popupRowH:    root.px(22)
        readonly property int popupCheck:   root.px(22)
        readonly property int popupSheetRadius: 8
        readonly property int popupHiliteRadius: 5
        readonly property int rowH:         root.px(38)
        readonly property int rowPadX:      root.px(16)
        readonly property int  windowShadowBleed:       root.px(40)
        readonly property int  windowShadowYOn:         root.px(18)
        readonly property int  windowShadowYOff:         root.px(6)
        readonly property real windowShadowOpacityOn:  root.px(0.28)
        readonly property real windowShadowOpacityOff: root.px(0.12)
    }
}
