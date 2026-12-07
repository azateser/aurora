import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Aurora.Design
import Aurora.Services
import "../components"

// Menu bar. Olculer Figma macOS 27 kitinin 1512px masaustu frame'inden
// piksel piksel olculdu:
//   bar 34 yuksek, kenar bosluk 10, item 24 yuksek, hover kapsulu TAM
//   yuvarlak (radius 12), item ici yatay padding 10 (metin kutulari
//   arasi olculen bosluk 20.3), metin SF Pro 13 (cap-height 9.8).
//
// Sag grup: Wi-Fi, arama, denetim merkezi, ardindan tarih ve saat.
// Figma'da tarih ile saat tek ogenin icinde ve aralari 6px.
PanelWindow {
    id: bar

    // Pencere tam ekran: acilan menu barin disina tasar, 34px'lik bir
    // pencerede cizilemez. Masaustu alani yine yalnizca bar kadar
    // kisitlanir (exclusiveZone).
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: appleMenu.open ? WlrKeyboardFocus.Exclusive
                                                : WlrKeyboardFocus.None

    // Pencere tam ekran oldugu icin tiklamalar varsayilan olarak
    // yutulurdu; yalnizca bar seridi (ve menu acikken tum ekran)
    // girdi alir.
    mask: Region {
        item: appleMenu.open ? null : barStrip
    }
    exclusiveZone: Tokens.size.barHeight

    // Ortak menu bar ogesi: hover'da yuvarlak vurgu.
    component BarItem: Rectangle {
        id: item

        property alias text: label.text
        property int weight: Tokens.font.weightSemibold
        // App Name Figma'da solda 11px padding tasir, digerleri 9.
        property int padL: Tokens.size.barItemPadH
        property bool interactive: true
        signal activated

        // Genislik advanceWidth'ten: Text.implicitWidth glyph'in gorsel
        // sinirindan yan yataklar kadar genis, Figma'nin CSS'te verdigi
        // genislik ise ilerleme genisligi. implicitWidth kullanilinca
        // kutular CSS'e gore sisip padding'i 9 yerine 8'e cekmek
        // gerekiyordu; bu sekilde CSS'in 9'u dogrudan calisiyor.
        implicitWidth:  metrics.advanceWidth + item.padL + Tokens.size.barItemPadH
        implicitHeight: Tokens.size.barItemH

        TextMetrics {
            id: metrics
            font: label.font
            text: label.text
        }

        radius: Tokens.size.barItemRadius
        color: "transparent"

        // Figma CSS "Selection": ogeden 4px tasan, 25px yuksekliginde,
        // tam yuvarlak (radius 100) ve 0.5px yukari kaydirilmis bir
        // katman. Ogenin kendi radius'u 4 - bu ikisi ayri.
        Rectangle {
            z: -1
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -Tokens.size.barSelDy
            width:  parent.width + Tokens.size.barSelBleed * 2
            height: Tokens.size.barSelH
            radius: Tokens.size.barSelRadius
            color:  Tokens.color.barSel
            visible: item.interactive && hover.hovered
        }

        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            x: item.padL
            color: Tokens.color.barText
            // variableAxes ifadesi Text scope'unda cozuluyor; agirligi
            // buradan aliyor ki disaridaki item.weight'e baglanabilsin.
            property int wght: item.weight
            font {
                // Figma CSS ailesi 'SF Pro' (variable), Tokens'in
                // varsayilani 'SF Pro Text' (statik optik varyant).
                family:    Tokens.font.barFamily
                // Qt weight'i statik agirliklara yuvarliyor (590 -> 600),
                // variable eksen dogrudan verilince gercek deger cikiyor.
                // opsz 17: 'SF Pro' ailesinin varsayilani 28 ve 13px'te
                // metni belirgin dar ciziyor; 17 metin optigi.
                // font.weight ayrica verilmemeli: Qt once ona gore kalin
                // bir yuz secer, sonra eksen de uzerine biner ve metin
                // olmasi gerekenden kalin cizilir. Agirlik yalnizca
                // eksenden gelir.
                variableAxes: ({ "wght": label.wght, "opsz": 17 })
                pixelSize: Tokens.size.barFontSize
                // tracking() tasarim px bekler; barFontSize olcek
                // uygulanmis haldir (px(13)=19), 13 verilmezse yanlis
                // dala (-0.26) dusuyordu. Deger ekranda tarandi:
                // 0.06 -> %1.12 sapma (0.00 %1.56, -0.10 %1.49).
                letterSpacing: Tokens.font.tracking(13)
            }
        }

        HoverHandler { id: hover; enabled: item.interactive }
        TapHandler {
            enabled: item.interactive
            onTapped: item.activated()
        }
    }

    // Durum ikonu ogesi: metin yerine vektor ikon tasir.
    component BarIconItem: Rectangle {
        id: iconItem

        property string kind: "wifi"
        signal activated

        implicitWidth:  glyph.implicitWidth + Tokens.size.barItemPadH * 2
        implicitHeight: Tokens.size.barItemH

        radius: Tokens.size.barItemRadius
        color: iconHover.hovered ? Tokens.color.barSel : "transparent"

        BarIcons {
            id: glyph
            anchors.centerIn: parent
            kind: iconItem.kind
            color: Tokens.color.barText
        }

        HoverHandler { id: iconHover }
        TapHandler { onTapped: iconItem.activated() }
    }

    // Apple menusu. macOS'un standart maddeleri; eylemler ileride
    // baglanacak (TODO), simdilik yalnizca gorunum ve yerlesim.
    // Ikonlar SF Symbols karakteri (SF Pro, 'ss15'). Figma bar menusu
    // de ayni yontemi kullaniyor. Kod noktalari fontun PUA bloklari
    // izgara halinde render edilip gorsel olarak dogrulandi.
    readonly property var appleMenuModel: [
        { label: I18n.tr("bar.about"),    symbol: "\u{100174}" },
        { kind: "separator" },
        { label: I18n.tr("bar.settings"), symbol: "\u{10035F}" },
        { label: I18n.tr("bar.store"),       symbol: "\u{100215}", enabled: false },
        { kind: "separator" },
        { label: I18n.tr("bar.recents"),         kind: "submenu" },
        { kind: "separator" },
        { label: I18n.tr("bar.forceQuit"),   symbol: "\u{100060}", shortcut: "⌥⌘⎋" },
        { kind: "separator" },
        { label: I18n.tr("bar.sleep"),               symbol: "\u{1001B9}" },
        { label: I18n.tr("bar.restart"),  symbol: "\u{1001A7}" },
        { label: I18n.tr("bar.shutdown"),           symbol: "\u{1001A8}" },
        { kind: "separator" },
        { label: I18n.tr("bar.lock"),     symbol: "\u{1003A0}", shortcut: "⌃⌘Q" },
        { label: I18n.tr("bar.logout"),   symbol: "\u{10026E}", shortcut: "⇧⌘Q" }
    ]

    function toggleAppleMenu(item) {
        if (appleMenu.open) { appleMenu.open = false; return }
        const p = item.mapToItem(bar.contentItem, 0, item.height)
        appleMenu.model        = bar.appleMenuModel
        appleMenu.anchorX      = p.x
        appleMenu.anchorBottom = p.y + Tokens.size.barMenuGap
        appleMenu.open         = true
    }

    // Menu acikken disariya tiklamak kapatir. Menuden ONCE tanimli
    // ve z'si dusuk: aksi halde tam ekran kaplayip menunun hover ve
    // tiklamalarini yutuyor.
    MouseArea {
        anchors.fill: parent
        z: 99
        visible: appleMenu.open
        onPressed: appleMenu.open = false
    }

    ContextMenu {
        id: appleMenu
        z: 100
        // Bar menusu barin altindan asagi dogru acilir ve ok tasimaz.
        flipY: true
        showArrow: false
        // TODO: eylemleri bagla (sistem ayarlari, kilit, oturum vb.)
        onTriggered: entry => console.log("apple menu:", entry.label)
    }

    Rectangle {
        id: barStrip
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: Tokens.size.barHeight
        color: Tokens.color.glass

        RowLayout {
            anchors {
                fill: parent
                leftMargin:   Tokens.size.barPadL
                rightMargin:  Tokens.size.barPadR
                topMargin:    Tokens.size.barPadV
                bottomMargin: Tokens.size.barPadV
            }
            spacing: 0

            // Apple menusu
            BarIconItem {
                id: appleItem
                kind: "apple"
                onActivated: bar.toggleAppleMenu(appleItem)
            }

            // Aktif uygulama adi. Figma CSS: font-weight 860.
            BarItem {
                // TODO: aktif pencere adi - KWin toplevel takibi gerekiyor
                text: "Aurora"
                weight: Tokens.font.weightAppName
                padL: Tokens.size.barAppPadL
            }

            // Uygulama menuleri. Figma: File, Edit, View, Item, Window, Help
            // Figma CSS: her menu ogesi "Body/Emphasized", weight 590.
            Repeater {
                model: [I18n.tr("bar.file"), I18n.tr("bar.edit"), I18n.tr("bar.view"), I18n.tr("bar.item"), I18n.tr("bar.window"), I18n.tr("bar.help")]

                BarItem {
                    required property string modelData
                    text: modelData
                    weight: Tokens.font.weightMenuBar
                }
            }

            Item { Layout.fillWidth: true }

            // Sag grup: durum ikonlari ve saat
            BarIconItem { kind: "wifi" }
            BarIconItem { kind: "search" }
            BarIconItem { kind: "control" }

            // Tarih ve saat. Figma CSS "Date and Time": iki ayri etiket,
            // aralarinda 8px gap, blogun solunda 9px padding, ikisi de
            // 13.1px/590. Tek metin olarak birlestirilirse aradaki
            // bosluk font'un bosluk genisligine baglanirdi.
            RowLayout {
                spacing: Tokens.size.barClockGap
                Layout.leftMargin: Tokens.size.barClockPadL

                Text {
                    id: dateLabel
                    color: Tokens.color.barText
                    font {
                        family:    Tokens.font.family
                        pixelSize: Tokens.size.barClockFont
                        weight:    Tokens.font.weightMenuBar
                    }
                }

                Text {
                    id: timeLabel
                    color: Tokens.color.barText
                    font {
                        family:    Tokens.font.family
                        pixelSize: Tokens.size.barClockFont
                        weight:    Tokens.font.weightMenuBar
                    }
                }

                Timer {
                    interval: 1000
                    running:  true
                    repeat:   true
                    triggeredOnStart: true
                    onTriggered: {
                        const now = new Date()
                        dateLabel.text = Qt.formatDateTime(now, "ddd d MMM")
                        timeLabel.text = Qt.formatDateTime(now, "HH:mm")
                    }
                }
            }
        }
    }
}
