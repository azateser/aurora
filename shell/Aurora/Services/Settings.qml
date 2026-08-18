pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias dockSize:      data.dockSize
    property alias dockMagnify:   data.dockMagnify
    property alias dockMagnifyOn: data.dockMagnifyOn

    readonly property int dockIconMax: dockMagnifyOn
        ? Math.max(dockSize + 1, dockMagnify) : dockSize

    readonly property bool ready: file.loaded

    FileView {
        id: file

        path: Quickshell.env("HOME") + "/.config/aurora/settings.json"

        watchChanges: true
        atomicWrites: true

        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => { if (err === FileViewError.FileNotFound) writeAdapter() }

        JsonAdapter {
            id: data
            property int  dockSize:      50
            property int  dockMagnify:   100
            property bool dockMagnifyOn: true
        }
    }
}
