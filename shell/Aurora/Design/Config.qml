pragma Singleton
import QtQuick

QtObject {
    // Varsayilan duvar kagidi macOS 27 Figma kitinden (dark/light).
    // Tokens.dark degisince otomatik degisir.
    readonly property string wallpaperDark:
        Qt.resolvedUrl("../../../assets/wallpapers/macos-dark.png")
    readonly property string wallpaperLight:
        Qt.resolvedUrl("../../../assets/wallpapers/macos-light.png")

    // Kullanici kendi gorselini secerse bu doldurulur.
    property string wallpaperOverride: ""

    // Secim Wallpaper.qml'de yapilir (Config, Tokens'a bagli olamaz).
    property string wallpaper: wallpaperOverride

    property real glassBlur: 48
    property real glassSaturation: 1.6
}
