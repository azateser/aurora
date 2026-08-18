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

    readonly property Process target: Process {
        running: true
        command: ["sh", "-c",
            Quickshell.shellDir + "/../helper/aurora-minimize-target"]
        stdinEnabled: true
    }

    function setIconRect(uuid, x, y, w, h) {
        if (!target.running) return
        target.write(uuid + " " + Math.round(x) + " " + Math.round(y)
                   + " " + Math.round(w) + " " + Math.round(h) + "\n")
    }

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

    function syncTitleAction() {
        run("kwriteconfig6 --file kwinrc --group Windows "
          + "--key TitlebarDoubleClickCommand " + Settings.titleDblClick + "; "
          + "qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1")
    }

    readonly property Connections watch: Connections {
        target: Settings
        function onMinimizeFxChanged() { root.sync() }
        function onTitleDblClickChanged() { root.syncTitleAction() }
    }

    Component.onCompleted: { sync(); syncTitleAction() }
}
