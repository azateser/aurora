pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var registry: ({
        "aurora-settings": { name: I18n.tr("settings.title") }
    })

    property var openFn: ({})

    function isAurora(id) { return registry[id] !== undefined }

    function open(id) {
        const f = openFn[id]
        if (!f) return false
        f()
        return true
    }

    function register(id, fn) {
        const m = openFn
        m[id] = fn
        openFn = m
    }
}
