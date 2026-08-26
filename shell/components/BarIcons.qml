import QtQuick
import QtQuick.Effects
import Quickshell
import Aurora.Design

// Menu bar ikonlari (Apple logosu dahil). SVG'ler Figma macOS 27
// kitinden dogrudan disa aktarildi (assets/bar/), boylece sekiller
// birebir. Apple logosu ayrica zorunlu: U+F8FF Apple'in telifli
// glyph'i ve SF Pro'nun serbest surumunde yok.
//
// Kaynak SVG'ler fill="white" tasir; bar rengine uymalari icin
// MultiEffect ile boyaniyor. Bu Qt surumunde layer.effect'in rengini
// calisma aninda degistirmek guvenilir degil (MenuPanel'de ayni not),
// o yuzden renk Tokens'tan tek seferde baglaniyor.
Item {
    id: root

    // "apple" | "wifi" | "search" | "control"
    property string kind: "wifi"
    property color  color: Tokens.color.barText

    // Her ikon kendi Figma viewBox olcusunde: wifi 17x12, arama 13x13,
    // denetim 14x14. Ortak bir kutuya sigdirmak oranlari bozar.
    readonly property real boxW: kind === "apple"  ? Tokens.size.barIconAppleW
                              : kind === "wifi"   ? Tokens.size.barIconWifiW
                              : kind === "search" ? Tokens.size.barIconSearch
                                                  : Tokens.size.barIconControlW
    readonly property real boxH: kind === "apple"  ? Tokens.size.barIconAppleH
                              : kind === "wifi"   ? Tokens.size.barIconWifiH
                              : kind === "search" ? Tokens.size.barIconSearch
                                                  : Tokens.size.barIconControlH

    implicitWidth:  boxW
    implicitHeight: boxH

    Image {
        id: glyph
        anchors.centerIn: parent
        // Figma CSS: Apple logosu dikeyde 1.5px yukarida durur.
        anchors.verticalCenterOffset: root.kind === "apple"
            ? -Tokens.size.barIconAppleDy : 0

        width:  root.boxW
        height: root.boxH

        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true

        // Vektorden buyuk raster uret ki olceklenince kirilmasin.
        sourceSize.width:  root.boxW * 4
        sourceSize.height: root.boxH * 4

        source: "file://" + Quickshell.shellDir
                + "/../assets/bar/" + root.kind + ".svg"

        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: root.color
        }
    }
}
