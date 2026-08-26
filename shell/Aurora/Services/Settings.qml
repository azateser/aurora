pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias dockSize:      data.dockSize
    property alias stackView:    data.stackView
    property alias showDownloads: data.showDownloads
    property alias stackDisplay: data.stackDisplay
    property alias stackSort:    data.stackSort
    property alias dockMagnify:   data.dockMagnify
    property alias dockMagnifyOn: data.dockMagnifyOn
    property alias dockEdge:      data.dockEdge
    property alias minimizeFx:    data.minimizeFx
    property alias titleDblClick: data.titleDblClick
    property alias minToIcon:     data.minToIcon
    property alias autoHide:      data.autoHide
    property alias bounceOnOpen:  data.bounceOnOpen
    property alias showDots:      data.showDots
    property alias showRecent:    data.showRecent

    readonly property int dockIconMax: dockMagnifyOn
        ? Math.max(dockSize + 1, dockMagnify) : dockSize

    readonly property bool ready: file.loaded

    property bool saving: false

    readonly property Timer flush: Timer {
        interval: 220
        onTriggered: {
            root.saving = true
            file.writeAdapter()
            quiet.restart()
        }
    }

    readonly property Timer quiet: Timer {
        interval: 400
        onTriggered: root.saving = false
    }

    FileView {
        id: file

        path: Quickshell.env("HOME") + "/.config/aurora/settings.json"

        watchChanges: true
        atomicWrites: true

        onFileChanged: if (!root.saving) reload()
        onAdapterUpdated: flush.restart()
        onLoadFailed: err => { if (err === FileViewError.FileNotFound) writeAdapter() }

        JsonAdapter {
            id: data
            property int  dockSize:      50
            property int  dockMagnify:   100
            property bool dockMagnifyOn: true
            property string dockEdge:    "bottom"
            property string minimizeFx:  "genie"
            property string titleDblClick: "Maximize"
            property bool minToIcon:     true
            property bool autoHide:      false
            property bool bounceOnOpen:  true
            property bool showDots:      true
            property bool showRecent:    true
            // Downloads yigini (macOS sag tik menusu birebir)
            property bool   showDownloads: true
            property string stackSort:    "dateAdded"   // name|dateAdded|dateModified|dateCreated|kind
            property string stackDisplay: "stack"       // stack|folder
            property string stackView:    "automatic"   // fan|grid|list|automatic
        }
    }
}
