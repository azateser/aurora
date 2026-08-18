pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var effectOf: ({
        "genie":  "magiclamp",
        "scale":  "scale",
        "squash": "squash"
    })

    readonly property Process apply: Process {}

    function run(js) {
        apply.command = ["sh", "-c", js]
        apply.running = true
    }

    function sync() {
        const want = effectOf[Settings.minimizeFx]
        if (!want) return

        let cmd = ""
        for (const key in effectOf) {
            const fx = effectOf[key]
            cmd += "qdbus6 org.kde.KWin /Effects "
                 + "org.kde.kwin.Effects." + (fx === want ? "loadEffect" : "unloadEffect")
                 + " " + fx + " >/dev/null 2>&1; "
            cmd += "kwriteconfig6 --file kwinrc --group Plugins --key "
                 + fx + "Enabled " + (fx === want ? "true" : "false") + "; "
        }
        run(cmd)
    }

    readonly property Connections watch: Connections {
        target: Settings
        function onMinimizeFxChanged() { root.sync() }
    }

    Component.onCompleted: sync()
}
