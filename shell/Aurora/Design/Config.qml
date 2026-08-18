pragma Singleton
import QtQuick

QtObject {
    // Ilk bulunan kullanilir; hicbiri yoksa duz renk cizilir.
    readonly property var wallpaperCandidates: [
        "/usr/share/wallpapers/cachyos-wallpapers/north.png",
        "/usr/share/backgrounds/default.png",
        "/usr/share/wallpapers/Next/contents/images/1920x1080.png"
    ]

    property string wallpaper: wallpaperCandidates[0]

    property real glassBlur: 48
    property real glassSaturation: 1.6
}
