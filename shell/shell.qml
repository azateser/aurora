//@ pragma UseQApplication
import QtQuick
import Quickshell
import Aurora.Design
import "modules"
import "apps/settings"

ShellRoot {
    // Olcegi birincil ekrana gore otomatik ayarla (macOS gibi; ayar yok).
    Component.onCompleted: Tokens.uiScale = Tokens.scaleFor(Quickshell.screens[0])
    Connections {
        target: Quickshell
        function onScreensChanged() {
            Tokens.uiScale = Tokens.scaleFor(Quickshell.screens[0])
        }
    }

    Wallpaper {}
    TopBar    {}
    Dock      {}

    SettingsWindow {}
}
