import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property var window: null
    property bool focused: true

    function undecorate() { delay.restart() }

    readonly property Timer delay: Timer {
        interval: 260
        onTriggered: strip.running = true
    }

    readonly property string js:
        "var L = workspace.windowList ? workspace.windowList() : workspace.clientList();\n"
      + "for (var i = 0; i < L.length; i++) {\n"
      + "  var w = L[i];\n"
      + "  if (!w || !w.caption) continue;\n"
      + "  if (String(w.caption).indexOf("
      + JSON.stringify(root.window ? root.window.title : "System Settings")
      + ") < 0) continue;\n"
      + "  w.noBorder = true;\n}"

    readonly property Process strip: Process {
        command: ["sh", "-c",
            "f=$(mktemp /tmp/aurora-chrome-XXXXXX.js); cat > \"$f\" <<'AURORA_JS'\n"
          + root.js + "\nAURORA_JS\n"
          + "id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript \"$f\" 2>/dev/null); "
          + "qdbus6 org.kde.KWin \"/Scripting/Script$id\" org.kde.kwin.Script.run >/dev/null 2>&1; "
          + "sleep 1; rm -f \"$f\""]
    }
}
