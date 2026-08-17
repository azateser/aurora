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
        revision; pinRevision
        const out = []
        for (const c of pinned) {
            const e = find(c)
            if (!e) continue
            if (removed[e.id]) continue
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
        interval: 700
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

    // ── Sabitleme ────────────────────────────────────────────────
    // Kaldırılan uygulamalar burada tutulur; pinned listesi sabit
    // kalır, model bu kümeyi süzer.
    property var removed: ({})
    property int pinRevision: 0

    function isPinned(item) {
        pinRevision
        return item ? removed[item.id] !== true : false
    }

    function togglePinned(item) {
        if (!item) return
        const r = removed
        if (r[item.id]) delete r[item.id]
        else r[item.id] = true
        removed = r
        pinRevision++
    }

    // ── Bağlam menüsü eylemleri ──────────────────────────────────
    function run(cmd) {
        launcher.command = ["sh", "-c", cmd]
        launcher.running = true
    }

    function binOf(item) {
        if (!item || !item.exec) return ""
        return item.exec.split(" ")[0].split("/").pop()
    }

    function quitApp(item) {
        const b = binOf(item)
        if (b) run("pkill -TERM -x " + JSON.stringify(b))
    }

    function hideApp(item) {
        // KWin'de pencere gizleme için minimize edilir
        const b = binOf(item)
        if (b) run("pkill -STOP -x " + JSON.stringify(b) + " 2>/dev/null; true")
    }

    function showInFiles(item) {
        if (!item) return
        const path = "/usr/share/applications/" + item.id + ".desktop"
        run("xdg-open " + JSON.stringify(path.replace(/\/[^/]+$/, "")))
    }

    // Oturum açılışında başlat: ~/.config/autostart altına kopyala
    function autostartPath(item) {
        return "$HOME/.config/autostart/" + item.id + ".desktop"
    }

    property var autostartSet: ({})
    property int autoRevision: 0

    readonly property Process autoScan: Process {
        running: true
        command: ["sh", "-c",
                  "ls -1 \"$HOME/.config/autostart\" 2>/dev/null | sed 's/\\.desktop$//'"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const n = line.trim()
                if (!n) return
                const s = root.autostartSet
                if (!s[n]) { s[n] = true; root.autostartSet = s; root.autoRevision++ }
            }
        }
    }

    function isAutostart(item) {
        autoRevision
        return item ? autostartSet[item.id] === true : false
    }

    function toggleAutostart(item) {
        if (!item) return
        const p = autostartPath(item)
        if (isAutostart(item)) {
            run("rm -f " + p)
            const s = autostartSet; delete s[item.id]
            autostartSet = s; autoRevision++
        } else {
            run("mkdir -p \"$HOME/.config/autostart\" && "
              + "cp /usr/share/applications/" + item.id + ".desktop " + p
              + " 2>/dev/null || true")
            const s = autostartSet; s[item.id] = true
            autostartSet = s; autoRevision++
        }
    }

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
