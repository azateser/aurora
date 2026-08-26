import QtQuick
import Quickshell
import Quickshell.Wayland
import Aurora.Design

PanelWindow {
    id: wall

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: -1

    Image {
        id: source
        anchors.fill: parent
        source: Config.wallpaper !== ""
                  ? Config.wallpaper
                  : (Tokens.dark ? Config.wallpaperDark
                                 : Config.wallpaperLight)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }
}
