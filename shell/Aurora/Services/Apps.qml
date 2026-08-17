pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

QtObject {
    id: root

    // Dock'ta sabitlenmiş uygulamalar. Her giriş bir aday listesi tutar;
    // ilk kurulu olan kullanılır, hiçbiri yoksa giriş atlanır.
    readonly property var pinned: [
        ["org.kde.dolphin", "nautilus", "thunar", "pcmanfm"],
        ["firefox", "chromium", "google-chrome", "org.kde.falkon"],
        ["thunderbird", "org.kde.kmail2", "evolution"],
        ["org.telegram.desktop", "signal-desktop", "discord"],
        ["org.kde.konsole", "Alacritty", "alacritty", "kitty", "foot"],
        ["org.kde.kate", "code", "code-oss", "zed", "org.gnome.TextEditor"],
        ["org.kde.gwenview", "org.gnome.Loupe", "eog"],
        ["mpv", "vlc", "org.kde.haruna"],
        ["org.kde.elisa", "spotify", "rhythmbox"],
        ["org.kde.kcalc", "org.gnome.Calculator"],
        ["systemsettings", "org.gnome.Settings"]
    ]

    // Kurulu uygulamalar: id -> { name, icon, exec }
    property var entries: ({})

    // Quickshell'in DesktopEntries API'si bu pakette boş dönüyor,
    // .desktop dosyaları doğrudan okunuyor.
    readonly property Process scan: Process {
        running: true
        command: ["sh", "-c", `
            for d in "$HOME/.local/share/applications" \\
                     /usr/local/share/applications \\
                     /usr/share/applications; do
              [ -d "$d" ] || continue
              for f in "$d"/*.desktop; do
                [ -f "$f" ] || continue
                id=$(basename "$f" .desktop)
                name=$(grep -m1 '^Name=' "$f" | cut -d= -f2-)
                icon=$(grep -m1 '^Icon=' "$f" | cut -d= -f2-)
                exe=$(grep -m1 '^Exec=' "$f" | cut -d= -f2-)
                nodisp=$(grep -m1 '^NoDisplay=' "$f" | cut -d= -f2-)
                [ "$nodisp" = "true" ] && continue
                [ -z "$name" ] && continue
                printf '%s\\t%s\\t%s\\t%s\\n' "$id" "$name" "$icon" "$exe"
              done
            done
        `]

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const p = line.split("\t")
                if (p.length < 4 || !p[0]) return
                const e = root.entries
                if (!e[p[0]]) {
                    e[p[0]] = { id: p[0], name: p[1], icon: p[2], exec: p[3] }
                    root.entries = e
                    root.revision++
                }
            }
        }
    }

    // entries bir JS nesnesi olduğu için değişimi QML'e bildirmek üzere
    // ayrı bir sayaç tutulur.
    property int revision: 0

    function find(candidates) {
        for (const id of candidates)
            if (entries[id]) return entries[id]
        return null
    }

    // ── Çöp kutusu ───────────────────────────────────────────────
    property bool trashFull: false

    readonly property Process trashCheck: Process {
        running: true
        command: ["sh", "-c",
                  "ls -A \"$HOME/.local/share/Trash/files\" 2>/dev/null | head -1"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => root.trashFull = line.trim().length > 0
        }
    }

    readonly property Timer trashPoll: Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: trashCheck.running = true
    }

    readonly property var pinnedModel: {
        revision
        const out = []
        for (const c of pinned) {
            const e = find(c)
            if (!e) continue
            out.push({
                id:   e.id,
                name: e.name,
                icon: e.icon ? Quickshell.iconPath(e.icon, true) : "",
                exec: e.exec,
                cls:  e.id
            })
        }
        return out
    }

    // Ayırıcının sağındaki bölüm
    readonly property var trailingModel: [{
        id:   "aurora.trash",
        name: "Çöp",
        icon: Quickshell.iconPath(trashFull ? "user-trash-full" : "user-trash", true),
        exec: "xdg-open trash:///",
        cls:  "aurora.trash"
    }]

    readonly property var model: pinnedModel.concat(trailingModel)

    readonly property int splitAt: pinnedModel.length

    // ── Çalışan uygulamalar ──────────────────────────────────────
    // KWin, wlr-foreign-toplevel-management protokolünü desteklemiyor
    // (ToplevelManager boş döner), bu yüzden süreç listesi taranır.
    property var runningSet: ({})
    property int runRevision: 0

    readonly property Process runScan: Process {
        running: true
        command: ["sh", "-c", "ps -eo comm= | sort -u"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const n = line.trim().toLowerCase()
                if (!n) return
                const s = root.runningSet
                if (!s[n]) { s[n] = true; root.runningSet = s; root.runRevision++ }
            }
        }
    }

    readonly property Timer runPoll: Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: { root.runningSet = ({}); runScan.running = true }
    }

    function isRunning(item) {
        runRevision
        if (!item || !item.exec) return false

        // Exec'ten çalıştırılabilir dosya adını çıkar
        const bin = item.exec.split(" ")[0].split("/").pop().toLowerCase()
        if (runningSet[bin]) return true

        // ps comm alanı 15 karakterle kesilir
        const short = bin.substring(0, 15)
        return runningSet[short] === true
    }

    function firstWindow(item) { return null }

    readonly property Process launcher: Process {}

    // Açıksa pencereye geç, değilse başlat. Yeni açıldıysa true döner
    // (dock zıplama animasyonunu buna göre tetikler).
    function activate(item) {
        if (!item || !item.exec) return false
        const wasRunning = isRunning(item)

        // Exec alanındaki %f, %u gibi yer tutucular temizlenir
        const cmd = item.exec.replace(/%[fFuUdDnNickvm]/g, "").trim()
        launcher.command = ["sh", "-c", cmd + " &"]
        launcher.running = true
        return !wasRunning
    }
}
