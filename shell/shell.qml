//@ pragma UseQApplication
import QtQuick
import Quickshell
import Aurora.Design
import Aurora.Controls
import Aurora.Services
import "modules"
import "apps/settings"
import "apps/launcher"
import "components"

ShellRoot {
    // Olcegi birincil ekrana gore otomatik ayarla (macOS gibi; ayar yok).
    Component.onCompleted: Tokens.uiScale = Tokens.scaleFor(Quickshell.screens[0])
    Connections {
        target: Quickshell
        function onScreensChanged() {
            Tokens.uiScale = Tokens.scaleFor(Quickshell.screens[0])
        }
    }

    // Duvar kagidi bu surumde kapali: kullanicinin kendi masaustunu
    // eziyordu. Gelistirmede test icin acilabilir.
    // Wallpaper {}
    // Menu bar bu surumde gizli: gorunum Figma'ya oturdu ama menu
    // eylemleri henuz bagli degil (yalnizca Apple menusu var) ve
    // uygulama adi aktif pencereyi izlemiyor.
    // TopBar    {}

    Dock {
        onEmptyTrashRequested: trashAlert.open = true
        onLauncherRequested: applications.open = true
        onStackRequested: (cx, topY) => {
            if (stack.open) { stack.open = false; return }
            stack.anchorX = cx
            stack.anchorY = topY
            stack.open = true
        }
    }

    // macOS: Downloads yigini, copun solunda.
    StackPanel {
        id: stack
    }

    // macOS 26/27: Launchpad kaldirildi, yerine Spotlight'in
    // Applications gorunumu geldi.
    Applications { id: applications }

    // macOS: cop bosaltmadan once onay sorar. Kendi tam ekran
    // katmaninda; dock'un penceresi yalnizca dock kalinligi kadar.
    AuroraAlert {
        id: trashAlert
        title: "Are you sure you want to permanently erase "
             + "the items in the Trash?"
        message: "You can't undo this action."
        acceptText: "Empty Trash"
        cancelText: "Cancel"
        iconSource: "file://" + Quickshell.shellDir
                  + "/../assets/icons/aurora.trash-full.png"
        onAccepted: { Apps.emptyTrash(); open = false }
        onRejected: open = false
    }

    SettingsWindow {}
}
