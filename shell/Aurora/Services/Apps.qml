pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Aurora.Design

QtObject {
    id: root

    readonly property var pinned: [
        ["org.kde.dolphin", "nautilus", "thunar", "pcmanfm"],
        ["firefox", "chromium", "google-chrome", "org.kde.falkon"],
        ["thunderbird", "org.kde.kmail2", "evolution"],
        ["org.telegram.desktop", "signal-desktop", "discord"],
        ["com.mitchellh.ghostty", "org.kde.konsole", "Alacritty", "kitty", "foot"],
        ["code", "org.kde.kate", "code-oss", "zed", "org.gnome.TextEditor"],
        ["org.kde.gwenview", "org.gnome.Loupe", "eog"],
        ["mpv", "vlc", "org.kde.haruna"],
        ["org.kde.elisa", "spotify", "rhythmbox"],
        ["org.kde.kcalc", "org.gnome.Calculator"],
        ["cachyos-pi", "org.kde.discover", "gnome-software", "pamac-manager"],
        ["aurora-settings", "systemsettings", "org.gnome.Settings"]
    ]

    property var entries: ({})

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
                name=$(awk -v loc="$(printenv LC_ALL || true)" -v msg="$(printenv LC_MESSAGES || true)" -v lang="$(printenv LANG || true)" '
                    BEGIN {
                        if (loc == "") loc = msg
                        if (loc == "") loc = lang
                        modifier = ""
                        pos = index(loc, "@")
                        if (pos) { modifier = substr(loc, pos); loc = substr(loc, 1, pos-1) }
                        sub(/[.].*$/, "", loc)
                        language = loc
                        sub(/_.*/, "", language)
                        if (loc == "C" || loc == "POSIX") loc = language = ""
                    }
                    /^[[]/ {
                        if (inside) exit
                        inside = ($0 == "[Desktop Entry]")
                        next
                    }
                    inside && /^Name(=|[[])/ {
                        eq = index($0, "=")
                        if (eq) names[substr($0, 1, eq-1)] = substr($0, eq+1)
                    }
                    END {
                        if (loc != "" && modifier != "" && names["Name[" loc modifier "]"] != "") print names["Name[" loc modifier "]"]
                        else if (loc != "" && names["Name[" loc "]"] != "") print names["Name[" loc "]"]
                        else if (language != "" && modifier != "" && names["Name[" language modifier "]"] != "") print names["Name[" language modifier "]"]
                        else if (language != "" && names["Name[" language "]"] != "") print names["Name[" language "]"]
                        else print names["Name"]
                    }
                ' "$f")
                icon=$(grep -m1 '^Icon=' "$f" | cut -d= -f2-)
                exe=$(grep -m1 '^Exec=' "$f" | cut -d= -f2-)
                nodisp=$(grep -m1 '^NoDisplay=' "$f" | cut -d= -f2-)
                cats=$(grep -m1 '^Categories=' "$f" | cut -d= -f2-)
                [ "$nodisp" = "true" ] && continue
                [ -z "$name" ] && continue
                printf '%s\\t%s\\t%s\\t%s\\t%s\\n' \\
                       "$id" "$name" "$icon" "$exe" "$cats"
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
                    e[p[0]] = { id: p[0], name: p[1], icon: p[2], exec: p[3],
                                categories: p[4] || "" }
                    root.entries = e
                    root.revision++
                }
            }
        }
    }

    readonly property Timer rescan: Timer {
        interval: 20000
        running: true
        repeat: true
        onTriggered: if (!scan.running) scan.running = true
    }


    property int revision: 0

    readonly property string iconDir:
        Qt.resolvedUrl("../../../assets/icons/")

    property var localIcons: ({})
    property int iconRevision: 0

    readonly property string iconPathFs:
        iconDir.toString().replace("file://", "")

    readonly property Process iconScan: Process {
        command: ["sh", "-c", "true"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const f = line.trim()
                if (!f || f === "README.md") return
                const id = f.replace(/\.(svg|png)$/i, "")
                const m = root.localIcons
                if (!m[id]) { m[id] = f; root.localIcons = m; root.iconRevision++ }
            }
        }
    }

    readonly property Component _iconInit: Component {
        QtObject {
            Component.onCompleted: {
                root.iconScan.command = ["sh", "-c",
                    "ls -1 " + root.iconPathFs + " 2>/dev/null"]
                root.iconScan.running = true

                root.cfgRead.command = ["sh", "-c",
                    "cat \"$HOME/.config/aurora/dock.json\" 2>/dev/null; echo"]
                root.cfgRead.running = true
            }
        }
    }

    property var _iconStarter: _iconInit.createObject(root)

    readonly property string blankIcon: iconDir + "_blank.png"

    function iconFor(id, themeName) {
        iconRevision
        if (localIcons[id]) return iconDir + localIcons[id]
        return themeName ? Quickshell.iconPath(themeName, true) : ""
    }

    function hasLocalIcon(id) {
        iconRevision
        return localIcons[id] !== undefined
    }

    function find(candidates) {
        for (const id of candidates)
            if (entries[id]) return entries[id]
        return null
    }

    // macOS Applications gorunumu kategorileri App Store'dan alir.
    // Freedesktop kategorilerini o gruplara esliyoruz; eslesmeyenler
    // "Other" (macOS 26.1'de "Utilities" bu adi aldi).
    readonly property var categoryMap: ({
        "AudioVideo": "Entertainment", "Audio": "Entertainment",
        "Video": "Entertainment", "Player": "Entertainment",
        "Music": "Entertainment", "Photography": "Photo & Video",
        "Graphics": "Photo & Video", "Development": "Developer Tools",
        "IDE": "Developer Tools", "TextEditor": "Developer Tools",
        "Network": "Social", "Chat": "Social", "InstantMessaging": "Social",
        "Email": "Productivity", "Office": "Productivity",
        "WordProcessor": "Productivity", "Spreadsheet": "Productivity",
        "Presentation": "Productivity", "Calendar": "Productivity",
        "WebBrowser": "Social", "Game": "Games",
        "System": "Utilities", "Settings": "Utilities",
        "TerminalEmulator": "Utilities", "FileManager": "Utilities",
        "Utility": "Utilities", "Archiving": "Utilities",
        "Security": "Utilities", "Monitor": "Utilities",
        "Education": "Education", "Science": "Education"
    })

    function categoryOf(entry) {
        const raw = (entry && entry.categories) || ""
        for (const c of raw.split(";")) {
            const m = root.categoryMap[c.trim()]
            if (m) return m
        }
        return "Other"
    }

    // Applications panelinin modeli: tum uygulamalar, ada gore sirali.
    readonly property var allApps: {
        revision
        const out = []
        for (const id in entries) {
            const e = entries[id]
            if (!e.name) continue
            out.push({
                id: e.id, name: AuroraApps.isAurora(e.id) ? AuroraApps.registry[e.id].name : e.name,
                icon: iconFor(e.id, e.icon),
                macIcon: hasLocalIcon(e.id),
                exec: e.exec, cls: e.id,
                category: categoryOf(e)
            })
        }
        out.sort((a, b) => a.name.localeCompare(b.name))
        return out
    }

    readonly property var categories: {
        const seen = {}
        for (const a of allApps) seen[a.category] = true
        const out = Object.keys(seen).sort()
        // "Other" her zaman sonda
        const i = out.indexOf("Other")
        if (i >= 0) { out.splice(i, 1); out.push("Other") }
        return out
    }

    property bool trashFull: false

    // Cikti her zaman tek satir ("1" veya "0"); SplitParser bos ciktida
    // hic tetiklenmedigi icin cop bosalinca durum guncellenmiyordu.
    readonly property Process trashCheck: Process {
        running: true
        command: ["sh", "-c",
                  "[ -n \"$(ls -A \"$HOME/.local/share/Trash/files\" "
                  + "2>/dev/null)\" ] && echo 1 || echo 0"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => root.trashFull = line.trim() === "1"
        }
    }

    // Cop islemlerinden hemen sonra durumu tazelemek icin: islem
    // asenkron bittigi icin tek kontrol erken kaliyor.
    readonly property Timer trashRecheck: Timer {
        interval: 120
        repeat: true
        property int left: 0
        onTriggered: {
            trashCheck.running = true
            if (--left <= 0) running = false
        }
    }

    function refreshTrash() {
        trashCheck.running = true
        trashRecheck.left = 6
        trashRecheck.restart()
    }

    readonly property Timer trashPoll: Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: trashCheck.running = true
    }

    readonly property var leadingModel: [{
        id:   "aurora.apps",
        name: I18n.tr("dock.tooltip.applications"),
        icon: iconFor("aurora.apps", "applications-all"),
        macIcon: hasLocalIcon("aurora.apps"),
        // Kendi Applications panelimizi acar (bkz. apps/launcher).
        exec: "",
        cls:  "aurora.apps",
        launcher: true
    }]

    readonly property var pinnedModel: {
        revision; pinRevision
        const out = []

        const groups = pinned.concat(extraPins.map(id => [id]))

        for (const c of groups) {
            const e = find(c)
            if (!e) continue
            if (removed[e.id]) continue
            out.push({
                id:   e.id,
                name: AuroraApps.isAurora(e.id) ? AuroraApps.registry[e.id].name : e.name,
                icon: iconFor(e.id, e.icon),
                macIcon: hasLocalIcon(e.id),
                exec: e.exec,
                cls:  e.id
            })
        }

        if (savedOrder.length > 0) {
            const pos = {}
            savedOrder.forEach((id, i) => pos[id] = i)
            out.sort((a, b) => {
                const pa = pos[a.id] !== undefined ? pos[a.id] : 9999
                const pb = pos[b.id] !== undefined ? pos[b.id] : 9999
                return pa - pb
            })
        }
        return out
    }

    function saveOrder(ids) {
        // Minimized-window entries carry a per-session uuid; persisting them
        // would leave stale ids in dock.json after every reboot.
        savedOrder = ids.filter(id => id.indexOf("aurora.min.") !== 0)
        saveConfig()
    }

    function addToDock(id) {
        if (!id || extraPins.indexOf(id) >= 0) return
        const inPinned = pinned.some(g => g.indexOf(id) >= 0)
        if (!inPinned) { extraPins = extraPins.concat([id]) }
        const r = removed; delete r[id]; removed = r
        pinRevision++
        saveConfig()
    }

    property var recentIds: []
    property var seenRunning: ({})

    function sweepRecent() {
        for (const id in root.seenRunning) {
            const e = root.entries[id]
            if (!e) continue
            if (!root.isRunning({ id: id, exec: e.exec })) {
                delete root.seenRunning[id]
                root.noteRecent(id)
            }
        }
    }

    function noteRecent(id) {
        if (!id) return
        const r = recentIds.filter(x => x !== id)
        r.unshift(id)
        recentIds = r.slice(0, Tokens.size.dockRecentMax)
    }

    readonly property var runningModel: {
        revision; runRevision; pinRevision; recentIds
        const pinnedIds = {}
        const seenBins = {}
        for (const a of pinnedModel) {
            pinnedIds[a.id] = true
            const b = (a.exec || "").split(" ")[0].split("/").pop()
            if (b) seenBins[b] = true
        }

        const out = []
        for (const id in entries) {
            if (pinnedIds[id]) continue
            const e = entries[id]

            const bin = (e.exec || "").split(" ")[0].split("/").pop()
            if (!bin || seenBins[bin]) continue
            seenBins[bin] = true
            const item = {
                id: e.id, name: AuroraApps.isAurora(e.id) ? AuroraApps.registry[e.id].name : e.name,
                icon: iconFor(e.id, e.icon),
                macIcon: hasLocalIcon(e.id),
                exec: e.exec, cls: e.id, temporary: true
            }
            const live = isRunning(item)
            if (live) root.seenRunning[e.id] = true
            const recent = Settings.showRecent
                         && root.recentIds.indexOf(e.id) >= 0
            if (live || recent) out.push(item)
        }
        return out
    }

    readonly property var minimizedModel: {
        winRevision
        if (Settings.minToIcon) return []
        const out = []
        for (const id in windows)
            for (const w of windows[id]) {
                if (!w.minimized) continue
                out.push({
                    id: "aurora.min." + w.uuid,
                    name: w.title || id,
                    icon: iconFor(id, id),
                    macIcon: hasLocalIcon(id),
                    exec: "", cls: "aurora.minwin",
                    uuid: w.uuid, minwin: true
                })
            }
        return out
    }

    // Downloads yigini: macOS'ta copun solunda durur, tiklaninca
    // klasordeki son dosyalar izgara halinde acilir.
    property var downloadFiles: []
    property int downloadRevision: 0

    readonly property Process downloadScan: Process {
        running: true
        // Klasor adi yerellestirilmis olabilir (or. "Indirilenler");
        // XDG kullanici dizinlerinden okunur. Siralama macOS'un
        // sag tik menusundeki secenege gore yapilir.
        command: ["sh", "-c", root.downloadCmd]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const l of String(text).split("\n")) {
                    const n = l.trim()
                    if (n !== "") out.push(n)
                }
                root.downloadFiles = out
                root.downloadRevision++
            }
        }
    }

    readonly property Timer downloadPoll: Timer {
        interval: 4000
        running: true
        repeat: true
        onTriggered: downloadScan.running = true
    }

    // macOS siralama secenekleri. Ad disindakiler zaman damgasina gore;
    // Linux'ta "eklenme" ve "olusturma" icin en yakin karsiliklar
    // sirasiyla ctime (durum degisimi) ve birth time'dir.
    readonly property string downloadCmd: {
        const s = Settings.stackSort
        const pre = 'd=$(xdg-user-dir DOWNLOAD 2>/dev/null); '
                  + '[ -d "$d" ] || d="$HOME/Downloads"; cd "$d" 2>/dev/null || exit 0; '
        // Klasorler sonunda "/" ile isaretlenir (list gorunumunde ok icin).
        if (s === "name")
            return pre + 'ls -1p | LC_ALL=C sort -f | head -40'
        if (s === "kind")
            return pre + 'for f in *; do [ -e "$f" ] || continue; '
                 + 'case "$f" in *.*) e="${f##*.}";; *) e="";; esac; '
                 + '[ -d "$f" ] && f="$f/"; printf "%s\t%s\n" "$e" "$f"; done '
                 + '| LC_ALL=C sort -f | cut -f2- | head -40'
        const key = s === "dateModified" ? "%Y"
                  : s === "dateCreated"  ? "%W"
                  : "%Z"      // dateAdded -> ctime
        return pre + 'for f in *; do [ -e "$f" ] || continue; '
             + 'n="$f"; [ -d "$f" ] && n="$f/"; '
             + 'printf "%s\t%s\n" "$(stat -c "' + key + '" "$f" 2>/dev/null)" "$n"; '
             + 'done | sort -rn | cut -f2- | head -40'
    }

    onDownloadCmdChanged: downloadScan.running = true

    function refreshDownloads() { downloadScan.running = true }

    // Dosya uzantisina gore ikon adi (freedesktop mime ikonlari).
    function fileIcon(name) {
        if (name.endsWith("/")) return "folder"
        const dot = name.lastIndexOf(".")
        const ext = dot > 0 ? name.slice(dot + 1).toLowerCase() : ""
        const map = {
            png: "image-x-generic", jpg: "image-x-generic",
            jpeg: "image-x-generic", gif: "image-x-generic",
            webp: "image-x-generic", svg: "image-svg+xml",
            bmp: "image-x-generic", ico: "image-x-generic",
            mp4: "video-x-generic", mkv: "video-x-generic",
            webm: "video-x-generic", mov: "video-x-generic",
            avi: "video-x-generic",
            mp3: "audio-x-generic", flac: "audio-x-generic",
            wav: "audio-x-generic", ogg: "audio-x-generic",
            m4a: "audio-x-generic",
            pdf: "application-pdf",
            zip: "application-zip", tar: "application-x-tar",
            gz: "application-x-gzip", xz: "application-x-xz",
            "7z": "application-x-7z-compressed",
            rar: "application-x-rar",
            txt: "text-x-generic", md: "text-x-generic",
            log: "text-x-generic",
            json: "application-json", xml: "text-xml",
            html: "text-html", css: "text-css",
            js: "text-x-javascript", ts: "text-x-typescript",
            py: "text-x-python", sh: "application-x-shellscript",
            c: "text-x-csrc", cpp: "text-x-c++src", h: "text-x-chdr",
            epub: "application-epub+zip",
            doc: "application-msword", docx: "application-msword",
            xls: "application-vnd.ms-excel",
            xlsx: "application-vnd.ms-excel",
            ppt: "application-vnd.ms-powerpoint",
            deb: "application-x-deb", rpm: "application-x-rpm",
            appimage: "application-x-executable",
            iso: "application-x-cd-image",
            desktop: "application-x-executable"
        }
        // Uzanti yoksa klasor olabilir; ayirt edemedigimiz icin
        // genel dosya ikonu.
        return map[ext] || "text-x-generic"
    }

    function fileIconUrl(name) {
        return Quickshell.iconPath(fileIcon(name), true)
            || Quickshell.iconPath("text-x-generic", true)
    }

    function openDownloadsFolder() {
        run('d=$(xdg-user-dir DOWNLOAD 2>/dev/null); '
          + '[ -d "$d" ] || d="$HOME/Downloads"; xdg-open "$d"')
    }

    function isFolder(name) { return name.endsWith("/") }

    // Yigin icinde alt klasore girme (macOS grid gorunumu).
    // Bos dizi = koke donuldu.
    property var stackPath: []
    property var stackSubFiles: []

    readonly property Process subScan: Process {
        command: ["sh", "-c", root.subScanCmd]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const l of String(text).split("\n")) {
                    const n = l.trim()
                    if (n !== "") out.push(n)
                }
                root.stackSubFiles = out
            }
        }
    }

    readonly property string subScanCmd: {
        if (stackPath.length === 0) return "true"
        const rel = stackPath.join("").replace(/"/g, '\\"')
        return 'd=$(xdg-user-dir DOWNLOAD 2>/dev/null); '
             + '[ -d "$d" ] || d="$HOME/Downloads"; '
             + 'cd "$d/' + rel + '" 2>/dev/null || exit 0; '
             + 'ls -1p | LC_ALL=C sort -f | head -40'
    }

    onSubScanCmdChanged: if (stackPath.length > 0) subScan.running = true

    function stackEnter(folder) {
        const p = stackPath.slice()
        p.push(folder)          // sonunda "/" var
        stackPath = p
    }

    function stackBack() {
        const p = stackPath.slice()
        p.pop()
        stackPath = p
        if (p.length === 0) stackSubFiles = []
    }

    function stackReset() { stackPath = []; stackSubFiles = [] }

    // Panelin gosterecegi liste: kokte downloadFiles, altta stackSubFiles
    readonly property var stackFiles:
        stackPath.length === 0 ? downloadFiles : stackSubFiles

    readonly property string stackTitle:
        stackPath.length === 0
          ? I18n.tr("dock.tooltip.downloads")
          : stackPath[stackPath.length - 1].slice(0, -1)

    function openStackItem(name) {
        if (isFolder(name)) { stackEnter(name); return false }
        const rel = stackPath.join("") + name
        run('d=$(xdg-user-dir DOWNLOAD 2>/dev/null); '
          + '[ -d "$d" ] || d="$HOME/Downloads"; '
          + 'xdg-open "$d/' + rel.replace(/"/g, '\\"') + '"')
        return true
    }

    function openDownload(name) {
        run("d=$(xdg-user-dir DOWNLOAD 2>/dev/null); "
          + "[ -d \"$d\" ] || d=\"$HOME/Downloads\"; "
          + "xdg-open \"$d/" + name.replace(/"/g, '\\"') + "\"")
    }

    readonly property var trailingModel: (Settings.showDownloads ? [{
        id:   "aurora.downloads",
        name: I18n.tr("dock.tooltip.downloads"),
        // macOS: "Stack" gorunumunde ikon en ustteki dosyayi gosterir,
        // "Folder" gorunumunde klasor ikonu kalir.
        icon: (Settings.stackDisplay === "stack"
               && downloadFiles.length > 0)
              ? fileIconUrl(downloadFiles[0])
              : iconFor("aurora.downloads", "folder-download"),
        macIcon: !(Settings.stackDisplay === "stack"
                   && downloadFiles.length > 0)
                 && hasLocalIcon("aurora.downloads"),
        exec: "",
        cls:  "aurora.downloads",
        stack: true
    }] : []).concat([{
        id:   "aurora.trash",
        name: I18n.tr("dock.tooltip.trash"),
        icon: trashFull
              ? iconFor("aurora.trash-full", "user-trash-full")
              : iconFor("aurora.trash", "user-trash"),
        macIcon: hasLocalIcon(trashFull ? "aurora.trash-full" : "aurora.trash"),
        exec: "xdg-open trash:///",
        cls:  "aurora.trash"
    }])

    readonly property var model:
        leadingModel.concat(pinnedModel).concat(runningModel)
                    .concat(minimizedModel).concat(trailingModel)

    readonly property int splitAt:
        leadingModel.length + pinnedModel.length + runningModel.length

    property var runningSet: ({})
    property int runRevision: 0

    readonly property Process runScan: Process {
        running: true
        command: ["sh", "-c",
                  "ps -u \"$USER\" -o comm= --no-headers | sort -u"]

        onExited: {
            const a = Object.keys(root.runningSet).sort().join(",")
            const b = Object.keys(root.pendingSet).sort().join(",")
            if (b.length > 0 && a !== b) {
                root.runningSet = root.pendingSet
                root.runRevision++

                const l = root.launching
                let changed = false
                for (const id in l) {
                    const e = root.entries[id]
                    if (e && root.isRunning({ id: id, exec: e.exec })) {
                        delete l[id]; changed = true
                    }
                }
                if (changed) { root.launching = l; root.launchRevision++ }
                root.sweepRecent()
            }
            root.pendingSet = ({})
        }
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const n = line.trim().toLowerCase()
                if (n) root.pendingSet[n] = true
            }
        }
    }

    property var pendingSet: ({})

    readonly property Timer runPoll: Timer {
        interval: (Object.keys(launching).length > 0 || busyUntil > 0)
                  ? 180 : 1500
        running: true
        repeat: true
        onTriggered: runScan.running = true
    }

    function isRunning(item) {
        runRevision
        if (!item || !item.exec) return false

        const bin = item.exec.split(" ")[0].split("/").pop().toLowerCase()
        if (runningSet[bin]) return true

        if (runningSet[bin.substring(0, 15)]) return true

        const stem = bin.split(/[-_.]/)[0]
        if (stem.length >= 3 && runningSet[stem]) return true

        const tail = (item.id || "").toLowerCase().split(".").pop()
        return tail.length >= 3 && runningSet[tail] === true
    }

    property var windows: ({})
    property int winRevision: 0

    readonly property Process winScan: Process {
        running: true
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const t = String(line).trim()
                if (t.indexOf("AWIN|") !== 0) return
                const p = t.split("|")
                if (p.length < 7) return
                const id = p[1]
                if (!root.pendingWins[id]) root.pendingWins[id] = []
                const arr = root.pendingWins[id]
                for (let k = 0; k < arr.length; k++)
                    if (arr[k].uuid === p[4]) return
                arr.push({ title: p[2], active: p[3] === "1",
                           uuid: p[4], order: parseInt(p[5]) || 0,
                           minimized: p[6] === "1", app: id })
            }
        }
        onExited: {
            const a = JSON.stringify(root.windows)
            const b = JSON.stringify(root.pendingWins)
            if (a !== b) { root.windows = root.pendingWins; root.winRevision++ }
            root.pendingWins = ({})
        }
    }

    property var pendingWins: ({})

    readonly property Timer winPoll: Timer {
        interval: 1200
        running: true
        repeat: true
        onTriggered: {
            if (winScan.running) return
            root.pendingWins = ({})
            winScan.command = ["sh", "-c",
                "S=$(date +%s%N); "
              + "f=$(mktemp /tmp/aurora-win-XXXXXX.js); "
              + "sed \"s/@STAMP@/$S/\" > \"$f\" <<'AJS'\n"
              + "var L = workspace.stackingOrder || workspace.windowList();\n"
              + "for (var i = 0; i < L.length; i++) {\n"
              + "  var w = L[i];\n"
              + "  if (!w || w.skipTaskbar || w.desktopWindow || w.dock) continue;\n"
              + "  var id = (w.desktopFileName || w.resourceClass || '')"
              + ".toString().toLowerCase().replace(/\\.desktop$/, '');\n"
              + "  print('AWIN@STAMP@|' + id + '|' + w.caption + '|'"
              + " + (w.active ? '1' : '0') + '|' + w.internalId + '|' + i"
              + " + '|' + (w.minimized ? '1' : '0'));\n}\n"
              + "AJS\n"
              + "id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "
              + "\"$f\" 2>/dev/null); "
              + "qdbus6 org.kde.KWin \"/Scripting/Script$id\" org.kde.kwin.Script.run "
              + ">/dev/null 2>&1; sleep 0.3; "
              + "journalctl --user -n 200 --no-pager 2>/dev/null "
              + "| grep -o \"AWIN$S|.*\" | sed \"s/^AWIN$S|/AWIN|/\"; "
              + "rm -f \"$f\""]
            winScan.running = true
        }
    }

    function windowsOf(item) {
        winRevision
        if (!item) return []
        const key = appKey(item)
        for (const id in windows) {
            if (id.indexOf(key) < 0) continue
            const list = windows[id]
            if (list.some(w => w.active)) return list
            let top = 0
            for (let i = 1; i < list.length; i++)
                if (list[i].order > list[top].order) top = i
            return list.map((w, i) => ({
                title: w.title, uuid: w.uuid,
                order: w.order, active: i === top
            }))
        }
        return []
    }

    readonly property Process focusProc: Process {}

    function focusWindow(uuid) {
        const js = "var L = workspace.stackingOrder || workspace.windowList();\n"
                 + "for (var i = 0; i < L.length; i++) {\n"
                 + "  if (String(L[i].internalId) !== " + JSON.stringify(uuid)
                 + ") continue;\n"
                 + "  if (L[i].minimized) L[i].minimized = false;\n"
                 + "  workspace.activeWindow = L[i];\n  break;\n}"
        focusProc.command = ["sh", "-c",
            "f=$(mktemp /tmp/aurora-focus-XXXXXX.js); cat > \"$f\" <<'AJS'\n"
          + js + "\nAJS\n"
          + "id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "
          + "\"$f\" 2>/dev/null); "
          + "qdbus6 org.kde.KWin \"/Scripting/Script$id\" org.kde.kwin.Script.run "
          + ">/dev/null 2>&1; sleep 0.4; rm -f \"$f\""]
        focusProc.running = true
        markBusy()
    }

    function restoreWindow(uuid) {
        focusProc.command = ["sh", "-c",
            "f=$(mktemp /tmp/aurora-res-XXXXXX.js); cat > \"$f\" <<'AJS'\n"
          + "var L = workspace.stackingOrder || workspace.windowList();\n"
          + "for (var i = 0; i < L.length; i++) {\n"
          + "  if (String(L[i].internalId) !== " + JSON.stringify(uuid) + ") continue;\n"
          + "  L[i].minimized = false;\n"
          + "  workspace.activeWindow = L[i];\n  break;\n}\n"
          + "AJS\n"
          + "id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "
          + "\"$f\" 2>/dev/null); "
          + "qdbus6 org.kde.KWin \"/Scripting/Script$id\" org.kde.kwin.Script.run "
          + ">/dev/null 2>&1; sleep 0.4; rm -f \"$f\""]
        focusProc.running = true
        markBusy()
    }

    function newWindow(item) {
        if (!item || !item.exec) return
        const cmd = item.exec.replace(/%[fFuUdDnNickvm]/g, "").trim()
        launcher.command = ["sh", "-c", "setsid -f " + cmd + " >/dev/null 2>&1"]
        launcher.running = true
    }

    function firstWindow(item) { return null }

    readonly property Process launcher: Process {}

    readonly property string cfgDir: "$HOME/.config/aurora"
    readonly property string cfgFile: cfgDir + "/dock.json"

    property var savedOrder: []

    readonly property Process cfgRead: Process {
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const t = String(line).trim()
                if (!t || t[0] !== "{") return
                try {
                    const j = JSON.parse(t)
                    root.removed    = j.removed || ({})
                    root.savedOrder = j.order   || []
                    root.extraPins  = j.extra   || []
                    root.pinRevision++
                } catch (e) { /* corrupt file: continue with defaults */ }
            }
        }
    }

    readonly property Process cfgWrite: Process {}

    function saveConfig() {
        const j = JSON.stringify({
            removed: removed,
            order:   savedOrder,
            extra:   extraPins
        })
        cfgWrite.command = ["sh", "-c",
            "mkdir -p " + cfgDir + " && cat > " + cfgFile + " <<'AURORA_EOF'\n"
            + j + "\nAURORA_EOF"]
        cfgWrite.running = true
    }

    property var extraPins: []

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
        saveConfig()
    }

    function moveToTrash(urls) {
        if (!urls || urls.length === 0) return
        const paths = urls.map(u =>
            "'" + String(u).replace("file://", "").replace(/'/g, "'\\''") + "'")
        run("command -v gio >/dev/null && gio trash " + paths.join(" ")
          + " || mv -f " + paths.join(" ")
          + " \"$HOME/.local/share/Trash/files/\" 2>/dev/null")
        refreshTrash()
    }

    function emptyTrash() {
        run("rm -rf \"$HOME/.local/share/Trash/files\"/* "
          + "\"$HOME/.local/share/Trash/info\"/* 2>/dev/null; true")
        trashFull = false
        refreshTrash()
    }

    function run(cmd) {
        launcher.command = ["sh", "-c", cmd]
        launcher.running = true
    }

    function binOf(item) {
        if (!item || !item.exec) return ""
        return item.exec.split(" ")[0].split("/").pop()
    }

    function kwin(js) {
        const f = "/tmp/aurora-kwin-$USER.js"
        run("cat > " + f + " <<'AURORA_JS'\n" + js + "\nAURORA_JS\n"
          + "qdbus6 org.kde.KWin /Scripting "
          + "org.kde.kwin.Scripting.loadScript " + f + " aurora-cmd "
          + ">/dev/null 2>&1; "
          + "qdbus6 org.kde.KWin /Scripting "
          + "org.kde.kwin.Scripting.start >/dev/null 2>&1; "
          + "sleep 0.4; qdbus6 org.kde.KWin /Scripting "
          + "org.kde.kwin.Scripting.unloadScript aurora-cmd >/dev/null 2>&1")
    }

    function winLoop(appId, body) {
        return "var L = workspace.windowList ? workspace.windowList()"
             + " : workspace.clientList();\n"
             + "for (var i = 0; i < L.length; i++) {\n"
             + "  var w = L[i];\n"
             + "  if (!w || w.skipTaskbar || w.desktopWindow || w.dock)"
             + " continue;\n"
             + "  var id = (w.desktopFileName || w.resourceClass || '')"
             + ".toString().toLowerCase().replace(/\\.desktop$/, '');\n"
             + "  if (id.indexOf('" + appId + "') < 0) continue;\n"
             + body + "\n}"
    }

    function appKey(item) {
        const id = (item.id || "").toLowerCase()
        const tail = id.split(".").pop()
        return tail.length >= 3 ? tail : id
    }

    function quitApp(item) {
        if (!item) return
        kwin(winLoop(appKey(item), "  w.closeWindow();"))
        markBusy()
    }

    function hideApp(item) {
        if (!item) return
        kwin(winLoop(appKey(item), "  w.minimized = true;"))
        markBusy()
    }

    function focusApp(item) {
        if (!item) return false
        kwin("var last = null;\n"
           + winLoop(appKey(item),
             "  if (w.minimized) w.minimized = false;\n"
           + "  workspace.activeWindow = w;\n"
           + "  last = w;")
           + "\nif (last) workspace.activeWindow = last;")
        return true
    }

    function showAllWindows(item) {
        if (!item) return
        kwin(winLoop(appKey(item), "  if (w.minimized) w.minimized = false;"))
    }

    function showInFiles(item) {
        if (!item) return
        const path = "/usr/share/applications/" + item.id + ".desktop"
        run("xdg-open " + JSON.stringify(path.replace(/\/[^/]+$/, "")))
    }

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

    property var launching: ({})
    property int launchRevision: 0

    property int busyUntil: 0

    readonly property Timer busyOff: Timer {
        interval: 2500
        onTriggered: root.busyUntil = 0
    }

    function markBusy() {
        busyUntil = 1
        busyOff.restart()
        runScan.running = true
    }

    function isLaunching(item) {
        launchRevision
        return item ? launching[item.id] === true : false
    }

    function cancelLaunch(item) {
        if (!item) return
        const l = launching; delete l[item.id]
        launching = l; launchRevision++
        const bin = (item.exec || "").split(" ")[0].split("/").pop()
        if (bin) run("pkill -f " + JSON.stringify(bin) + " 2>/dev/null; true")
    }

    function activate(item) {
        if (!item) return false

        if (item.minwin === true) { restoreWindow(item.uuid); return false }

        if (!item.exec) return false
        const wasRunning = isRunning(item)

        if (wasRunning) { focusApp(item); return false }

        if (isLaunching(item)) return false

        const cmd = item.exec.replace(/%[fFuUdDnNickvm]/g, "").trim()
        launcher.command = ["sh", "-c",
            "setsid -f " + cmd + " >/dev/null 2>&1"]
        launcher.running = true

        const l = launching; l[item.id] = true
        launching = l; launchRevision++
        noteRecent(item.id)

        return !wasRunning
    }
}
