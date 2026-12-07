import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Wayland._BackgroundEffect
import QtQuick.Shapes
import QtQuick.Effects
import Aurora.Design
import Aurora.Services
import Aurora.Controls
import "../components"

PanelWindow {
    id: dock

    readonly property string edge: Settings.dockEdge
    readonly property bool atTop:   edge === "top"
    readonly property bool atLeft:  edge === "left"
    readonly property bool atRight: edge === "right"
    readonly property bool vert:    atLeft || atRight

    function mainOf(px, py)  { return dock.vert ? py : px }
    function crossOf(px, py) { return dock.vert ? px : py }

    function maskMain(i, sz) {
        return dock.crossOf(plate.y, plate.x)
             + dock.centerOf(dock.order(i)) - sz / 2
    }
    function maskCross(sz) {
        const near = dock.atTop || dock.atLeft
        return dock.crossOf(plate.x, plate.y)
             + (near ? dock.padY : dock.padY + dock.base - sz)
    }

    anchors {
        top:    dock.vert ? true  : dock.atTop
        bottom: dock.vert ? true  : !dock.atTop
        left:   dock.vert ? dock.atLeft  : true
        right:  dock.vert ? dock.atRight : true
    }
    color: "transparent"

    property bool sinking: false

    property bool peek: false
    readonly property bool hidden: Settings.autoHide && !peek
                                   && dock.dragIndex < 0 && !menu.open

    readonly property Timer peekOff: Timer {
        interval: Tokens.size.dockHideDelay
        onTriggered: dock.peek = false
    }

    WlrLayershell.layer: dock.sinking ? WlrLayer.Bottom : WlrLayer.Top

    readonly property Timer sinkOff: Timer {
        interval: Tokens.size.dockSinkMs
        onTriggered: dock.sinking = false
    }

    function sink() { dock.sinking = true; sinkOff.restart() }
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: (Settings.autoHide ? 0
                    : dock.padY * 2 + base + Tokens.size.dockBottomGap)

    readonly property real plateR: base * Tokens.size.dockPlateRadius

    BackgroundEffect.blurRegion: Region {
        Region {
            x: plate.x
            y: plate.y + dock.plateR
            width: plate.width
            height: plate.height - dock.plateR * 2
        }
        Region {
            x: plate.x + dock.plateR
            y: plate.y
            width: plate.width - dock.plateR * 2
            height: plate.height
        }
        Region {
            shape: RegionShape.Ellipse
            x: plate.x; y: plate.y
            width: dock.plateR * 2; height: dock.plateR * 2
        }
        Region {
            shape: RegionShape.Ellipse
            x: plate.x + plate.width - dock.plateR * 2; y: plate.y
            width: dock.plateR * 2; height: dock.plateR * 2
        }
        Region {
            shape: RegionShape.Ellipse
            x: plate.x; y: plate.y + plate.height - dock.plateR * 2
            width: dock.plateR * 2; height: dock.plateR * 2
        }
        Region {
            shape: RegionShape.Ellipse
            x: plate.x + plate.width - dock.plateR * 2
            y: plate.y + plate.height - dock.plateR * 2
            width: dock.plateR * 2; height: dock.plateR * 2
        }

        Region {
            x: menu.open ? menu.panelX : 0
            y: menu.open ? menu.panelY : 0
            width:  menu.open ? menu.panelW : 0
            height: menu.open ? menu.panelH : 0
        }

        Region {
            readonly property bool on: menu.open && menu.subOpen
            x: on ? menu.subX : 0
            y: on ? menu.subY : 0
            width:  on ? menu.subW : 0
            height: on ? menu.subH : 0
        }
    }

    readonly property int iconMax: Tokens.px(Settings.dockIconMax)

    mask: Region {
        Region {
            readonly property int b: Tokens.size.menuShadowBlurMax
            x: menu.open ? menu.panelX - b : 0
            y: menu.open ? menu.panelY - b : 0
            width:  menu.open ? menu.panelW + b * 2 : 0
            height: menu.open ? menu.panelH + b * 2 : 0
        }

        Region {
            readonly property bool on: menu.open && menu.subOpen
            x: on ? menu.subX : 0
            y: on ? menu.subY : 0
            width:  on ? menu.subW : 0
            height: on ? menu.subH : 0
        }

        Region {
            readonly property int g: Tokens.size.dockBottomGap
            x: plate.x - (dock.atRight ? 0 : (dock.atLeft ? g : 0))
            y: plate.y - (dock.atTop ? g : 0)
            width:  plate.width  + (dock.vert ? g : 0)
            height: plate.height + (dock.vert ? 0 : g)
        }

        Region {
            readonly property int rise: (dock.active || dock.dragIndex >= 0)
                ? Math.max(0, dock.iconMax - dock.base - dock.padY) : 0
            x: dock.vert ? (dock.atLeft ? plate.x : plate.x - rise) : plate.x
            y: dock.vert ? plate.y : (dock.atTop ? plate.y : plate.y - rise)
            width:  dock.vert ? plate.width + rise : plate.width
            height: dock.vert ? plate.height : plate.height + rise
        }

        Region {
            readonly property int t: Tokens.size.dockRevealBand
            x: dock.vert ? (dock.atLeft ? 0 : dock.width - t) : 0
            y: dock.vert ? 0 : (dock.atTop ? 0 : dock.height - t)
            width:  dock.hidden ? (dock.vert ? t : dock.width) : 0
            height: dock.hidden ? (dock.vert ? dock.height : t) : 0
        }

        Region {
            readonly property bool on: dock.dragIndex >= 0 || menu.open
            x: 0
            y: on ? 0 : dock.height
            width:  on ? dock.width : 0
            height: on ? dock.height : 0
        }

        Region {
            x: 0
            y: dock.dragIndex >= 0 ? 0 : dock.height
            width:  dock.dragIndex >= 0 ? dock.width : 0
            height: dock.dragIndex >= 0 ? dock.height : 0
        }
    }

    readonly property int menuRoom: dock.vert
        ? dock.padY * 2 + dock.base
        + Tokens.size.dockBottomGap + Tokens.size.menuGap
        + Tokens.size.menuMaxWidth + Tokens.size.menuSubWidth
        + Tokens.space.xl
        // Menu yuksekligi sabit satir sayisindan degil, acik menunun
        // KENDI yuksekliginden gelir; Downloads menusu 17 satir ve
        // menuMaxRows (9) ile hesaplanan pencere ona yetmiyordu.
        : (menu.open ? menu.panelH : Tokens.size.menuMaxRows
                                   * Tokens.size.menuRowHeight)
        + Tokens.size.menuPadY * 2 + Tokens.size.menuGap
        + dock.padY * 2 + dock.base
        + Tokens.size.dockBottomGap + Tokens.space.xl

    readonly property int thickness: Math.max(
        dock.iconMax + Tokens.size.dockHoverSlack
      + Tokens.size.dockLiftRoom + Tokens.space.xl,
        dock.menuRoom)

    implicitHeight: dock.vert ? 0 : dock.thickness
    implicitWidth:  dock.vert ? dock.thickness : 0

    Component.onCompleted: { WindowFx.sync(); WindowFx.syncTitleAction() }

    readonly property Timer iconSync: Timer {
        interval: 1500
        running: true
        repeat: true
        onTriggered: {
            if (dock.dragIndex >= 0) return
            for (let i = 0; i < dock.apps.length; i++) {
                const wins = Apps.windowsOf(dock.apps[i])
                if (wins.length === 0) continue
                const sz = dock.base
                const scr = dock.screen
                const offX = dock.vert
                    ? (dock.atLeft ? 0 : (scr ? scr.width - dock.width : 0)) : 0
                const offY = dock.vert
                    ? (scr ? (scr.height - dock.height) / 2 : 0)
                    : (dock.atTop ? 0 : (scr ? scr.height - dock.height : 0))
                const cx = offX + plate.x + dock.centerOf(dock.order(i))
                const cy = offY + plate.y + dock.padY
                for (const w of wins)
                    WindowFx.setIconRect(w.uuid, cx - sz / 2, cy, sz, sz)
            }
        }
    }

    property var apps: Apps.model
    signal emptyTrashRequested()
    signal launcherRequested()

    readonly property int splitAt: Apps.splitAt

    // Kullanici ayari tasarim px'i cinsinden; arayuz olcegi uzerine biner.
    readonly property int  base: Tokens.px(Settings.dockSize)
    readonly property int  gap:  Math.round(Tokens.size.dockGapK * base)
    readonly property int  pad:  Math.round(Tokens.size.dockPadK * base)
    readonly property bool hasSplit: splitAt > 0 && splitAt < apps.length
    readonly property int  splitGap:
        hasSplit ? Math.round(Tokens.size.dockSplitGapK * base) : 0
    readonly property real maxScale: dock.iconMax / dock.base
    readonly property real reach: (base + gap) * Tokens.size.dockReachIcons
    readonly property int  padY: Math.round(Tokens.size.dockPadYK * base)

    readonly property real plateWidth:
        apps.length * base + (apps.length - 1) * gap + pad * 2 + splitGap

    function homeX(i) {
        return pad + i * (base + gap) + (i >= splitAt ? splitGap : 0)
    }
    function homeCenter(i) { return homeX(i) + base / 2 }

    property real cursor: 0
    property bool active: false

    property int hoverIndex: -1

    property int menuIndex: -1

    property string focusUuid: ""
    property int lastMinCount: -1

    Connections {
        target: Apps
        function onWinRevisionChanged() {
            let mins = 0
            const wm = Apps.windows
            for (const id in wm) mins += wm[id].length
            if (dock.lastMinCount >= 0 && mins < dock.lastMinCount) dock.sink()
            dock.lastMinCount = mins

            let cur = ""
            const w = Apps.windows
            for (const id in w)
                for (const x of w[id])
                    if (x.active) { cur = x.uuid; break }
            if (cur !== "" && cur !== dock.focusUuid) {
                if (dock.focusUuid !== "" && menu.open) menu.open = false
                dock.focusUuid = cur
            }
        }
    }

    function openMenu(i) {
        if (i < 0 || i >= apps.length) return
        menuIndex = i
        const app = apps[i]
        const running = Apps.isRunning(app)

        const opts = [
            { label: I18n.tr("dock.keep"), kind: "item",
              checked: !app.temporary && Apps.isPinned(app), act: "pin" },
            { label: I18n.tr("dock.login"), kind: "item",
              checked: Apps.isAutostart(app), act: "autostart" },
            { label: I18n.tr("dock.showInFileManager"), kind: "item",
              act: "reveal" }
        ]

        // Downloads yigini - macOS sag tik menusu birebir
        if (app.stack === true) {
            const S = Settings
            menu.model = [
                { label: I18n.tr("dock.sortBy"), kind: "header" },
                { label: I18n.tr("dock.name"),          kind: "item", act: "sort:name",
                  checked: S.stackSort === "name" },
                { label: I18n.tr("dock.dateAdded"),    kind: "item", act: "sort:dateAdded",
                  checked: S.stackSort === "dateAdded" },
                { label: I18n.tr("dock.dateModified"), kind: "item", act: "sort:dateModified",
                  checked: S.stackSort === "dateModified" },
                { label: I18n.tr("dock.dateCreated"),  kind: "item", act: "sort:dateCreated",
                  checked: S.stackSort === "dateCreated" },
                { label: I18n.tr("dock.kind"),          kind: "item", act: "sort:kind",
                  checked: S.stackSort === "kind" },
                { kind: "separator" },
                { label: I18n.tr("dock.displayAs"), kind: "header" },
                { label: I18n.tr("dock.folder"), kind: "item", act: "disp:folder",
                  checked: S.stackDisplay === "folder" },
                { label: I18n.tr("dock.stack"),  kind: "item", act: "disp:stack",
                  checked: S.stackDisplay === "stack" },
                { kind: "separator" },
                { label: I18n.tr("dock.viewContentAs"), kind: "header" },
                { label: I18n.tr("dock.fan"),       kind: "item", act: "view:fan",
                  checked: S.stackView === "fan" },
                { label: I18n.tr("dock.grid"),      kind: "item", act: "view:grid",
                  checked: S.stackView === "grid" },
                { label: I18n.tr("dock.list"),      kind: "item", act: "view:list",
                  checked: S.stackView === "list" },
                { label: I18n.tr("dock.automatic"), kind: "item", act: "view:automatic",
                  checked: S.stackView === "automatic" },
                { kind: "separator" },
                { label: I18n.tr("dock.options"), kind: "item", submenu: [
                    { label: I18n.tr("dock.remove"), kind: "item",
                      act: "stackremove" }
                ] },
                { kind: "separator" },
                { label: I18n.tr("dock.openDownloads"), kind: "item",
                  act: "opendownloads" }
            ]
            showMenuAt(i)
            return
        }

        if (app.cls === "aurora.trash") {
            menu.model = [
                { label: I18n.tr("common.open"), kind: "item", act: "open" },
                { label: I18n.tr("trash.empty"), kind: "item",
                  act: "emptytrash", enabled: Apps.trashFull }
            ]
            showMenuAt(i)
            return
        }

        const items = []
        const wins = Apps.windowsOf(app)

        if (wins.length > 0) {
            for (let w = 0; w < wins.length; w++) {
                items.push({
                    label: wins[w].title || app.name,
                    kind: "item",
                    checked: wins[w].active,
                    window: true,
                    act: "focuswin",
                    uuid: wins[w].uuid
                })
            }
            items.push({ kind: "separator" })
        }

        if (AuroraApps.isAurora(app.id)) {
            items.push({ label: I18n.tr("dock.settings"), kind: "item", act: "aurora" })
            items.push({ kind: "separator" })
        }

        if (running) {
            items.push({ label: I18n.tr("dock.newWindow"), kind: "item", act: "newwin" })
            items.push({ label: I18n.tr("dock.showAllWindows"), kind: "item",
                         act: "showall" })
            items.push({ kind: "separator" })
            items.push({ label: I18n.tr("dock.options"), kind: "item", submenu: opts })
            items.push({ kind: "separator" })
            items.push({ label: I18n.tr("common.hide"), kind: "item", act: "hide" })
            items.push({ label: I18n.tr("common.quit"),   kind: "item", act: "quit" })
        } else if (Apps.isLaunching(app)) {
            items.push({ label: I18n.tr("dock.options"), kind: "item", submenu: opts })
            items.push({ kind: "separator" })
            items.push({ label: I18n.tr("common.quit"), kind: "item", act: "quit" })
        } else {
            items.push({ label: I18n.tr("common.open"), kind: "item", act: "open" })
            items.push({ label: I18n.tr("dock.recents"), kind: "item",
                         enabled: false })
            items.push({ kind: "separator" })
            items.push({ label: I18n.tr("dock.options"), kind: "item", submenu: opts })
        }

        menu.model = items
        showMenuAt(i)
    }

    function showMenuAt(i) {
        if (!menu.open) {
            cursor = homeCenter(i)
            active = true
        }
        hoverIndex = -1

        const sz = dock.sizeOfApp(i)

        menu.flipX = dock.atRight
        menu.flipY = dock.atTop
        menu.vertEdge = dock.vert

        if (dock.vert) {
            const cy = plate.y + centerOf(order(i))
            menu.anchorX = dock.atLeft
                ? plate.x + plate.width + Tokens.size.menuSideGap
                : plate.x - Tokens.size.menuSideGap
            menu.anchorBottom = cy + Tokens.size.menuArrowX
            menu.arrowTarget = cy
        } else {
            const realCenter = plate.x + centerOf(order(i))
            menu.anchorX = realCenter - Tokens.size.menuArrowX
            menu.anchorBottom = dock.atTop
                ? plate.y + dock.padY + sz + Tokens.size.menuGap
                : plate.y + dock.pad + dock.base - sz - Tokens.size.menuGap
            menu.arrowTarget = realCenter
        }
        menu.open = true
    }

    function runMenuAction(entry) {
        if (menuIndex < 0 || !entry || !entry.act) return
        const app = apps[menuIndex]
        menu.open = false

        const a = entry.act
        if (a.indexOf("sort:") === 0) { Settings.stackSort = a.slice(5); return }
        if (a.indexOf("disp:") === 0) { Settings.stackDisplay = a.slice(5); return }
        if (a.indexOf("view:") === 0) { Settings.stackView = a.slice(5); return }

        switch (entry.act) {
            case "pin":
                if (app.temporary) Apps.addToDock(app.id)
                else Apps.togglePinned(app)
                break
            case "autostart": Apps.toggleAutostart(app); break
            case "reveal":    Apps.showInFiles(app);     break
            case "hide":      dock.sink(); Apps.hideApp(app); break
            case "quit":
                if (Apps.isLaunching(app)) Apps.cancelLaunch(app)
                Apps.quitApp(app)
                if (dock.bounceIndex === menuIndex) dock.bounceRaw = -1
                break
            case "showall":   Apps.showAllWindows(app);   break
            case "focuswin":  Apps.focusWindow(entry.uuid); break
            case "newwin":    Apps.newWindow(app);          break
            case "aurora":    AuroraApps.open(app.id);    break
            case "emptytrash": dock.emptyTrashRequested(); break
            case "opendownloads": Apps.openDownloadsFolder(); break
            case "stackremove": Settings.showDownloads = false; break

            case "open":
                if (app.launcher === true) {
                    dock.launcherRequested()
                    break
                }
                if (Apps.activate(app)) menuIndex >= 0
                                        && (dock.bounceRaw = menuIndex)
                break
        }
    }

    property real ease: 0
    Behavior on ease {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    onActiveChanged: ease = active ? 1 : 0

    // Buyutme egrisi: verilen mesafeye karsilik gelen olcek.
    // Hem hover hem surukleme bu tek fonksiyonu kullanir.
    function scaleFor(d) {
        if (ease <= 0.001) return 1.0
        if (d >= reach) return 1.0

        const flat = base * Tokens.size.dockFlatZone
        if (d <= flat) return 1.0 + (maxScale - 1.0) * ease

        const t = (d - flat) / (reach - flat)
        const raw = (1 + Math.cos(t * Math.PI)) / 2
        return 1.0 + (maxScale - 1.0) * Math.pow(raw, Tokens.size.dockCurve) * ease
    }

    function scaleAt(i) {
        // Surukleme sirasinda ikon order(i) yerinde durur; mesafeyi
        // eski (siralanmamis) konumdan olcmek boyut ile konumu
        // ayristirip ikonlarin ic ice girmesine yol aciyordu.
        return scaleFor(Math.abs(cursor - homeCenter(order(i))))
    }

    readonly property var layout: {
        dragHome; liftT; cursor; ease
        const n = apps.length
        const sizes = new Array(n)
        const centers = new Array(n)
        let run = 0

        const src = new Array(n)
        for (let i = 0; i < n; i++) {
            const o = Math.max(0, Math.min(n - 1, order(i)))
            if (src[o] === undefined) src[o] = i
        }
        let free = 0
        for (let i = 0; i < n; i++) {
            if (src.indexOf(i) >= 0) continue
            while (src[free] !== undefined) free++
            src[free] = i
        }

        // Boyut ve merkez AYNI dongude, ayni siralama indeksiyle
        // uretilir. Ayri dongulerde farkli indekslere yazmak surukleme
        // sirasinda ikonlarin ic ice girmesine yol aciyordu.
        for (let s = 0; s < n; s++) {
            const i = src[s]
            const gone = (dragIndex >= 0 && i === dragIndex)
            const own = gone ? heldSize : drawSize(i)

            sizes[s]   = own
            centers[s] = homeCenter(s) + run + (own - base) / 2

            if (gone) {
                // Kaldirilan ikon kendi yerinde kalir; actigi bosluk
                // SONRAKI ikonlara yansir. Kaymayi ayni adimda uygulamak
                // bir sonraki ikonu onun uzerine bindiriyordu.
                run += (own - base) * (1 - liftT) - liftT * (base + gap)
            } else {
                run += own - base
            }
        }


        const first = homeCenter(0)
        const last  = homeCenter(n - 1)
        const t = Math.max(0, Math.min(1, (cursor - first) / (last - first)))

        // Plate genisligi son ikonun SAG KENARINDAN turetilir; ayri
        // hesaplamak (plateWidth + total) kenarin ikonlardan bagimsiz
        // uzayip kisalmasina yol aciyordu.
        const span = n > 0
            ? centers[n - 1] + sizes[n - 1] / 2 + pad
            : pad * 2

        return { sizes: sizes, centers: centers, total: run,
                 anchor: run * t, span: span }
    }

    function centerOf(i) { return layout.centers[i] }
    function sizeOf(i)   { return layout.sizes[i] }

    // Uygulama indeksinden dogrudan boyut - cagri yerlerinde order()
    // unutulmasin diye.
    function sizeOfApp(i) { return layout.sizes[order(i)] }

    function drawSize(i) {
        const h = base * scaleAt(i)
        if (dragIndex < 0 || liftT <= 0.001 || i === dragIndex) return h

        // Konum order() ile ayni esleme uzerinden bulunmalidir; ayri
        // bir p indeksi kullanmak ikonlarin ic ice girmesine yol aciyordu.
        const step = base + gap
        const c = pad + order(i) * step + base / 2
        const d = Math.max(0, Math.abs(dragHome - c) - step / 2)
        // Egri scaleAt ile ayni olmalidir; ayri formul yazmak iki
        // hesabin ayrismasina yol aciyordu.
        const w = base * scaleFor(d)

        return h + (w - h) * liftT
    }

    property int  dragIndex: -1
    property int  dropIndex: -1
    property real dragScreenMain: 0
    property real dragCY: 0
    property real dragHome: 0
    property real grabDX: 0
    property real grabDY: 0
    property real heldSize: base
    property bool lifted: false

    property int  bounceIndex: Settings.bounceOnOpen ? bounceRaw : -1
    property int  bounceRaw: -1

    property int  pressedIndex: -1

    // Menu kapaninca sag tik karartmasi da kalkar. menuIndex ile
    // karsilastirmak yetmiyor: Quit gibi eylemler listeyi degistirdigi
    // icin indeks kayabiliyor ve karartma takili kaliyordu.
    Connections {
        target: menu
        function onOpenChanged() {
            if (!menu.open) dock.pressedIndex = -1
        }
    }

    property int  dropTarget: -1

    Timer {
        id: bounceTimeout
        interval: Tokens.size.dockBounceTimeout
        onTriggered: dock.bounceRaw = -1
    }
    onBounceIndexChanged: if (bounceIndex >= 0) bounceTimeout.restart()
                          else bounceTimeout.stop()
    property bool settling: false
    property int  lastDragged: -1
    property real settleFromX: 0
    property real settleFromY: 0
    property real settleFromSize: 0

    property real settleT: 1
    property bool settleAnim: true
    Behavior on settleT {
        enabled: dock.settleAnim
        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
    }

    Timer {
        id: settleGo
        interval: 1
        onTriggered: dock.settleT = 1
    }

    Timer {
        id: settleOff
        interval: 280
        onTriggered: dock.settling = false
    }

    property real liftT: 0
    Behavior on liftT {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    onLiftedChanged: liftT = lifted ? 1 : 0

    function order(i) {
        if (dragIndex < 0) return i

        if (i === dragIndex) return dropIndex

        const p = (i < dragIndex) ? i : i - 1
        return (p < dropIndex) ? p : p + 1
    }

    Item {
        id: plate

        // Genislik layout'tan gelir: ikonlarla ayni hesaptan turedigi
        // icin kenar her zaman son ikonla birlikte hareket eder.
        readonly property real mainLen: dock.layout.span
        readonly property real crossLen: dock.padY * 2 + dock.base

        width:  dock.vert ? crossLen : mainLen
        height: dock.vert ? mainLen  : crossLen

        // Ikonlar surukleme sirasinda 200ms animasyonla kayiyor; plate
        // aninda degisirse kenar ikonlardan once/sonra hareket ediyor.
        Behavior on width {
            enabled: dock.dragIndex >= 0
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
        Behavior on height {
            enabled: dock.dragIndex >= 0
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        x: dock.vert
             ? (dock.atLeft ? Tokens.size.dockBottomGap
                            : dock.width - plate.width - Tokens.size.dockBottomGap)
             : (dock.width - plate.width) / 2
        property real slip: dock.hidden
            ? plate.height + Tokens.size.dockBottomGap
              + Tokens.size.dockRevealBand : 0

        y: dock.vert
             ? (dock.height - plate.height) / 2
             : (dock.atTop ? Tokens.size.dockBottomGap - slip
                           : dock.height - plate.height
                             - Tokens.size.dockBottomGap + slip)

        Behavior on slip {
            NumberAnimation { duration: Tokens.size.dockHideMs
                              easing.type: Easing.OutCubic }
        }

        opacity: dock.hidden ? 0 : 1
        Behavior on opacity {
            NumberAnimation { duration: Tokens.size.dockHideMs }
        }

        Item {
            anchors.fill: parent

            // Figma: Fill + Shadow katmani
            Rectangle {
                anchors.fill: parent
                radius: dock.base * Tokens.size.dockPlateRadius
                color: Tokens.color.dockPlate
            }

            // Figma: Glass Effect - ustten ic isik, alttan ic golge
            Rectangle {
                anchors.fill: parent
                radius: dock.base * Tokens.size.dockPlateRadius
                gradient: Gradient {
                    GradientStop { position: 0.0
                                   color: Tokens.color.dockPlateTop }
                    GradientStop { position: 0.35
                                   color: "transparent" }
                    GradientStop { position: 1.0
                                   color: Tokens.color.dockPlateBot }
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: dock.base * Tokens.size.dockPlateRadius
                color: "transparent"
                border.width: 1
                border.color: Tokens.color.dockPlateEdge
            }
        }

        // Figma: 1px genislik, ikon yuksekligi kadar (36/36), #404040
        Rectangle {
            width: 1
            height: dock.base
            visible: dock.splitAt > 0 && dock.splitAt < dock.apps.length
            x: {
                const i = Math.max(1, Math.min(dock.apps.length - 1, dock.splitAt))
                const a = dock.centerOf(i - 1) + dock.sizeOf(i - 1) / 2
                const b = dock.centerOf(i) - dock.sizeOf(i) / 2
                return (a + b) / 2
            }
            y: dock.padY + (dock.base - height) / 2
            color: Tokens.color.separatorStrong
        }

        Repeater {
            id: icons
            model: dock.apps

            delegate: Item {
                id: slot
                required property var modelData
                required property int index

                readonly property bool held: dock.dragIndex === index

                readonly property bool pressed: dock.pressedIndex === index
                readonly property bool settlingMe:
                    dock.settling && dock.lastDragged === index

                property real size: {
                    dock.dragHome; dock.liftT; dock.cursor; dock.ease
                    const target = held ? dock.heldSize : dock.drawSize(index)
                    if (!settlingMe) return target
                    return dock.settleFromSize
                         + (target - dock.settleFromSize) * dock.settleT
                }

                width:  size
                height: size
                z: held ? 10 : 0

                readonly property real mainPos: {
                    const target = held
                        ? dock.dragScreenMain - (dock.vert ? plate.y : plate.x) - size / 2
                        : dock.centerOf(dock.order(index)) - size / 2
                    if (!settlingMe) return target
                    return dock.settleFromX
                         + (target - dock.settleFromX) * dock.settleT
                }

                readonly property real crossPos: {
                    const near = dock.atTop || dock.atLeft
                    const target = held ? dock.dragCY - size / 2
                                        : (near ? dock.padY
                                                : dock.padY + dock.base - size)
                    if (!settlingMe) return target
                    return dock.settleFromY
                         + (target - dock.settleFromY) * dock.settleT
                }

                x: dock.vert ? crossPos : mainPos
                y: dock.vert ? mainPos  : crossPos


                Behavior on x {
                    enabled: !slot.held && dock.dragIndex >= 0
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }

                property real bounce: 0

                Connections {
                    target: dock
                    function onBounceIndexChanged() {
                        if (dock.bounceIndex === slot.index) bounceAnim.restart()
                    }
                }

                SequentialAnimation {
                    id: bounceAnim
                    NumberAnimation {
                        target: slot; property: "bounce"; to: 1
                        duration: 260; easing.type: Easing.OutQuad
                    }
                    NumberAnimation {
                        target: slot; property: "bounce"; to: 0
                        duration: 260; easing.type: Easing.InQuad
                    }

                    onFinished: {
                        if (dock.bounceIndex !== slot.index) return
                        if (Apps.isRunning(slot.modelData))
                            dock.bounceRaw = -1
                        else
                            bounceAnim.restart()
                    }
                }

                Item {
                    id: tile

                    // SABIT boyut + GPU scale. width/height'i her frame
                    // degistirmek Qt'yi dokuyu yeniden olceklemeye zorluyor;
                    // sonuc ikonun boyu duzgun aksa bile titrek gorunuyor.
                    // Transform ile doku bir kez yuklenir, sadece olceklenir.
                    width:  dock.iconMax
                    height: dock.iconMax
                    x: (parent.width  - width)  / 2
                       + (dock.vert ? (near ? jump : -jump) : 0)
                    y: (parent.height - height) / 2
                       + (dock.vert ? 0 : (near ? jump : -jump))

                    readonly property real jump: slot.bounce * Tokens.size.dockBounce
                    readonly property bool near: dock.atTop || dock.atLeft

                    readonly property bool bare:
                        slot.modelData.macIcon === true

                    // Buyume dogrudan (dalga zaten yumusak), drop vurgusu
                    // ayri bir carpan olarak animasyonlu.
                    property real dropScale:
                        dock.dropTarget === slot.index ? 1.12 : 1.0
                    Behavior on dropScale {
                        NumberAnimation { duration: 120
                                          easing.type: Easing.OutCubic }
                    }

                    transformOrigin: Item.Center
                    scale: (slot.size / dock.iconMax) * dropScale

                    Image {
                        anchors.fill: parent
                        visible: !tile.bare
                        source: Apps.blankIcon
                        sourceSize.width: 256
                        sourceSize.height: 256
                        smooth: true
                        mipmap: false
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }

                    // macOS: yigin ikonu tek dosya degil, arkada birkac
                    // ogenin gorundugu bir kume. Stack gorunumunde ustteki
                    // dosya onde, sonraki ikisi hafif kaydirilmis arkada.
                    Repeater {
                        model: (slot.modelData.stack === true
                                && Settings.stackDisplay === "stack")
                               ? Math.min(2, Math.max(0,
                                   Apps.downloadFiles.length - 1))
                               : 0

                        Image {
                            required property int index

                            anchors.centerIn: parent
                            anchors.horizontalCenterOffset:
                                (index + 1) * parent.width * 0.045
                            anchors.verticalCenterOffset:
                                (index + 1) * parent.height * 0.045
                            z: -index - 1
                            width:  iconImg.width  * (1 - (index + 1) * 0.07)
                            height: iconImg.height * (1 - (index + 1) * 0.07)
                            opacity: 1 - (index + 1) * 0.18
                            source: Apps.fileIconUrl(
                                Apps.downloadFiles[index + 1] || "")
                            sourceSize.width:  256
                            sourceSize.height: 256
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            asynchronous: true
                        }
                    }

                    Image {
                        id: iconImg
                        anchors.centerIn: parent
                        width:  parent.width  * (tile.bare
                                ? Tokens.size.dockMacIconScale
                                : Tokens.size.dockIconInset)
                        height: parent.height * (tile.bare
                                ? Tokens.size.dockMacIconScale
                                : Tokens.size.dockIconInset)
                        source: slot.modelData.icon || ""
                        sourceSize.width: 256
                        sourceSize.height: 256
                        smooth: true
                        mipmap: false
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }

                    DropArea {
                        anchors.fill: parent
                        enabled: slot.modelData.cls === "aurora.trash"
                        keys: ["text/uri-list"]

                        onEntered: drag => {
                            dock.dropTarget = slot.index
                            drag.accept(Qt.MoveAction)
                        }
                        onExited: dock.dropTarget = -1

                        onDropped: drop => {
                            dock.dropTarget = -1
                            if (drop.hasUrls) {
                                Apps.moveToTrash(drop.urls)
                                drop.accept(Qt.MoveAction)
                            }
                        }
                    }

                    // Basma karartmasi ikonun kendi seklini takip eder;
                    // duz dikdortgen cop kutusu gibi kare olmayan
                    // ikonlarda kose tasmasi yapiyordu.
                    MultiEffect {
                        anchors.fill: iconImg
                        source: iconImg
                        brightness: -0.45
                        opacity: slot.pressed ? 1 : 0
                        visible: opacity > 0.01
                        Behavior on opacity {
                            NumberAnimation { duration: 90 }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: iconImg.status !== Image.Ready
                        text: slot.modelData.name.charAt(0)
                        color: Tokens.color.text
                        font {
                            family:    Tokens.font.pick(parent.height * 0.52)
                            pixelSize: parent.height * Tokens.size.dockFallbackScale
                            weight:    Tokens.font.weightSemibold
                        }
                    }
                }

                Rectangle {
                    visible: Settings.showDots
                             && Apps.isRunning(slot.modelData) && !slot.held
                    // macOS'ta nokta ikon boyutundan bagimsiz sabittir;
                    // yalnizca arayuz olcegi ile buyur.
                    width:  Tokens.size.dockDot
                    height: width
                    radius: width / 2
                    color: Tokens.color.runningDot

                    readonly property bool near: dock.atTop || dock.atLeft
                    readonly property int off: Tokens.size.dockDotGap

                    x: dock.vert
                         ? (near ? -width - off : slot.width + off)
                         : (slot.width - width) / 2
                    y: dock.vert
                         ? (slot.height - height) / 2
                         : (near ? -height - off : slot.height + off)
                }
            }
        }

    }

    // Yigin dock penceresine sigmaz (pencere yalnizca dock kalinligi
    // kadar); shell koku kendi katmaninda aciyor.
    signal stackRequested(real cx, real topY)

    function toggleStack(i) {
        Apps.refreshDownloads()
        dock.stackRequested(plate.x + centerOf(order(i)), plate.y)
    }

    ContextMenu {
        id: menu
        z: 100
        onTriggered: entry => dock.runMenuAction(entry)

        onOpenChanged: if (!open) {
            dock.menuIndex = -1
            dock.active = false
            dock.hoverIndex = -1
        }
    }

    Item {
        id: tip

        readonly property bool show:
            dock.hoverIndex >= 0 && dock.dragIndex < 0
            && dock.hoverIndex < dock.apps.length

        property string label: ""

        Connections {
            target: dock
            function onHoverIndexChanged() {
                if (dock.hoverIndex >= 0
                    && dock.hoverIndex < dock.apps.length)
                    tip.label = dock.apps[dock.hoverIndex].name || ""
            }
        }

        visible: opacity > 0.01
        opacity: show ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        property real t: show ? 1 : 0
        Behavior on t {
            NumberAnimation { duration: 105; easing.type: Easing.OutCubic }
        }

        readonly property real sc:
            Tokens.size.dockTipShrink
            + (1 - Tokens.size.dockTipShrink) * t

        transform: [
            Scale {
                origin.x: tip.width / 2
                origin.y: tip.height
                xScale: tip.sc
                yScale: tip.sc
            },
            Translate {
                y: (1 - tip.t) * Tokens.size.dockTipRise
            }
        ]

        // Figma: 49x18 kutu, metin 37x13 -> yatay 6, dikey 2.5
        width:  text.implicitWidth  + Tokens.size.tipPadH * 2
        height: text.implicitHeight + Tokens.size.tipPadV * 2 + arrowH

        readonly property Item icon:
            dock.hoverIndex >= 0 ? icons.itemAt(dock.hoverIndex) : null

        property real center: 0

        function syncCenter() {
            if (icon) {
                center = dock.vert
                    ? plate.y + icon.y + icon.height / 2
                    : plate.x + icon.x + icon.width / 2
            } else if (dock.hoverIndex >= 0) {
                const span = dock.vert ? dock.height : dock.width
                center = (span - dock.plateWidth) / 2
                       + dock.homeCenter(dock.hoverIndex)
            }
        }

        onIconChanged: { syncCenter(); syncY() }

        Connections {
            target: plate
            function onXChanged() { tip.syncCenter() }
            function onYChanged() { tip.syncY() }
        }
        Connections {
            target: dock
            function onLayoutChanged() { tip.syncCenter(); tip.syncY() }
        }

        readonly property real alongPos: Math.max(Tokens.space.sm,
            Math.min((dock.vert ? dock.height : dock.width)
                     - (dock.vert ? height : width) - Tokens.space.sm,
                     center - (dock.vert ? height : width) / 2))

        readonly property real acrossPos: tip.below
            ? anchorY + Tokens.size.dockTipGap
            : anchorY - (dock.vert ? width : height) - Tokens.size.dockTipGap

        x: dock.vert ? acrossPos : alongPos

        function place() {}

        Connections {
            target: dock
            function onHoverIndexChanged() { tip.place() }
        }
        Connections {
            target: plate
            function onXChanged() { tip.place() }
        }
        onWidthChanged: place()
        property real anchorY: 0

        readonly property bool below: dock.vert ? dock.atLeft : dock.atTop

        function syncY() {
            if (!icon) return
            if (dock.vert) {
                const j = icon.bounce * Tokens.size.dockBounce
                anchorY = tip.below
                    ? plate.x + icon.x + icon.width + j
                    : plate.x + icon.x - j
            } else {
                anchorY = tip.below
                    ? plate.y + icon.y + icon.height
                        + icon.bounce * Tokens.size.dockBounce
                    : plate.y + icon.y - icon.bounce * Tokens.size.dockBounce
            }
        }

        y: dock.vert ? alongPos : acrossPos

        readonly property real arrowH: dock.vert ? 0 : Tokens.size.dockTipArrow

        Shape {
            id: bubble
            anchors.fill: parent
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer

            transform: Scale {
                origin.x: tip.width / 2
                origin.y: tip.height / 2
                yScale: (!dock.vert && tip.below) ? -1 : 1
            }

            readonly property real w: tip.width
            readonly property real h: tip.height - tip.arrowH
            readonly property real r: Tokens.size.tipRadius
            readonly property real aw: tip.arrowH * 2
            readonly property real ah: tip.arrowH
            readonly property real ax: (w - aw) / 2

            ShapePath {
                strokeWidth: Tokens.size.tipBorderW
                strokeColor: Tokens.color.tipBorder
                fillColor: Tokens.color.tipBg
                joinStyle: ShapePath.RoundJoin

                startX: bubble.r; startY: 0

                PathLine { x: bubble.w - bubble.r; y: 0 }
                PathArc {
                    x: bubble.w; y: bubble.r
                    radiusX: bubble.r; radiusY: bubble.r
                }
                PathLine { x: bubble.w; y: bubble.h - bubble.r }
                PathArc {
                    x: bubble.w - bubble.r; y: bubble.h
                    radiusX: bubble.r; radiusY: bubble.r
                }

                PathLine { x: bubble.ax + bubble.aw; y: bubble.h }
                PathLine { x: bubble.ax + bubble.aw / 2
                           y: bubble.h + bubble.ah }
                PathLine { x: bubble.ax; y: bubble.h }

                PathLine { x: bubble.r; y: bubble.h }
                PathArc {
                    x: 0; y: bubble.h - bubble.r
                    radiusX: bubble.r; radiusY: bubble.r
                }
                PathLine { x: 0; y: bubble.r }
                PathArc {
                    x: bubble.r; y: 0
                    radiusX: bubble.r; radiusY: bubble.r
                }
            }
        }

        Text {
            id: text
            anchors.horizontalCenter: parent.horizontalCenter
            y: tip.below
                 ? tip.arrowH + (tip.height - tip.arrowH - implicitHeight) / 2
                 : (tip.height - tip.arrowH - implicitHeight) / 2
            text: tip.label
            color: Tokens.color.tipText
            font {
                family:    Tokens.font.pick(Tokens.size.tipFontSize)
                pixelSize: Tokens.size.tipFontSize
                letterSpacing: Tokens.font.tracking(Tokens.size.tipFontSize)
                weight:    Tokens.font.weightMedium
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        function overMenu(px, py) {
            if (!menu.open) return false
            if (px >= menu.panelX && px <= menu.panelX + menu.panelW
             && py >= menu.panelY && py <= menu.panelY + menu.panelH) return true
            return menu.subOpen
                && px >= menu.subX && px <= menu.subX + menu.subW
                && py >= menu.subY && py <= menu.subY + menu.subH
        }

        readonly property real originMain: dock.vert
            ? (dock.height - dock.plateWidth) / 2
            : (dock.width  - dock.plateWidth) / 2

        property real pressX: 0
        property real pressY: 0
        property int  candidate: -1

        function slotAt(lx, ly) {
            const near = dock.atTop || dock.atLeft
            for (let i = 0; i < dock.apps.length; i++) {
                const sz = dock.sizeOfApp(i)
                const c  = dock.centerOf(dock.order(i))
                const lo = near ? dock.padY : dock.pad + dock.base - sz
                const hi = near ? dock.padY + sz : dock.pad + dock.base
                if (lx >= c - sz / 2 && lx <= c + sz / 2
                 && ly >= lo && ly <= hi) return i
            }
            return -1
        }

        onPressed: (e) => {
            if (overMenu(e.x, e.y)) { e.accepted = false; return }
            const lx = dock.mainOf(e.x, e.y)
                     - dock.crossOf(plate.y, plate.x)
            const ly = dock.crossOf(e.x, e.y)
                     - dock.crossOf(plate.x, plate.y)
            const hit = slotAt(lx, ly)

            if (e.button === Qt.RightButton) {
                if (hit >= 0) {
                    // macOS: menu acikken ikon basili gorunur
                    dock.pressedIndex = hit
                    dock.openMenu(hit)
                } else {
                    menu.open = false
                    dock.pressedIndex = -1
                }
                candidate = -1
                return
            }

            menu.open = false
            candidate = hit
            if (candidate < 0) return
            dock.pressedIndex = hit
            pressX = e.x
            pressY = e.y
        }

        onPositionChanged: (e) => {
            if (menu.open) menuLeave.stop()
            const lx = dock.mainOf(e.x, e.y) - originMain
            const ly = dock.crossOf(e.x, e.y)
                     - dock.crossOf(plate.x, plate.y)

            if (pressed && candidate >= 0 && dock.dragIndex < 0
                && Math.hypot(e.x - pressX, e.y - pressY)
                   > Tokens.size.dockDragThreshold) {
                dock.grabDX = dock.mainOf(e.x, e.y)
                            - (dock.crossOf(plate.y, plate.x)
                               + dock.centerOf(dock.order(candidate)))
                dock.grabDY = ly - (dock.pad + dock.base
                                    - dock.sizeOfApp(candidate) / 2)
                dock.heldSize = dock.sizeOfApp(candidate)
                dock.pressedIndex = -1
                dock.dropIndex = candidate
                dock.dragIndex = candidate
            }

            if (dock.dragIndex >= 0) {
                dock.dragScreenMain = dock.mainOf(e.x, e.y) - dock.grabDX
                dock.dragCY = ly - dock.grabDY
                dock.lifted = ly < 0

                dock.cursor = lx
                dock.active = true

                dock.dragHome = dock.mainOf(e.x, e.y) - dock.grabDX - originMain

                const step = dock.base + dock.gap
                let n = 0
                for (let q = 0; q < dock.apps.length - 1; q++) {
                    const c = dock.pad + q * step + dock.base / 2
                    if (dock.dragHome > c) n += 1
                }
                dock.dropIndex = Math.max(0,
                    Math.min(dock.apps.length - 1, n))
                return
            }

            if (Settings.autoHide) {
                const band = Tokens.size.dockRevealBand + Tokens.size.dockHoverSlack
                const nearEdge = dock.vert
                    ? (dock.atLeft ? e.x <= band : e.x >= dock.width - band)
                    : (dock.atTop  ? e.y <= band : e.y >= dock.height - band)
                if (nearEdge || dock.peek) {
                    const inPlate = dock.vert
                        ? (dock.atLeft ? e.x <= plate.width + band
                                       : e.x >= dock.width - plate.width - band)
                        : (dock.atTop  ? e.y <= plate.height + band
                                       : e.y >= dock.height - plate.height - band)
                    if (nearEdge || inPlate) { dock.peek = true; peekOff.stop() }
                    else peekOff.restart()
                }
            }
            if (menu.open) return

            const near = dock.atTop || dock.atLeft
            const thick = dock.crossOf(plate.width, plate.height)

            const slack = dock.active ? Tokens.size.dockEnterLead : 0

            const lo = near
                ? -slack
                : (dock.active ? dock.padY + dock.base - dock.iconMax
                               : dock.padY)
            const hi = near
                ? (dock.active ? dock.padY + dock.iconMax : thick)
                : thick + slack

            const inside = ly >= lo && ly <= hi
                        && lx >= 0 && lx <= dock.plateWidth

            dock.cursor = lx
            dock.active = inside
            const hit = inside
                ? slotAt(dock.mainOf(e.x, e.y)
                         - dock.crossOf(plate.y, plate.x), ly) : -1
            if (hit >= 0) {
                hoverClear.stop()
                dock.hoverIndex = hit
            } else if (dock.hoverIndex >= 0) {
                hoverClear.restart()
            }
        }

        onReleased: (e) => {
            // Menu acikken karartma kalir (macOS davranisi); yalnizca
            // menu kapaninca temizlenir.
            if (!menu.open) dock.pressedIndex = -1

            if (dock.dragIndex < 0) {
                const hit = candidate
                candidate = -1
                pressX = 0
                pressY = 0
                if (hit >= 0) {
                    const item = dock.apps[hit]
                    if (item.launcher === true) dock.launcherRequested()
                    else if (item.stack === true) dock.toggleStack(hit)
                    else if (Apps.activate(item)) dock.bounceRaw = hit
                }
                return
            }
            candidate = -1
            pressX = 0
            pressY = 0

            dock.settleFromSize = dock.heldSize
            dock.settleFromX = dock.dragScreenMain
                             - (dock.vert ? plate.y : plate.x)
                             - dock.heldSize / 2
            dock.settleFromY = dock.dragCY - dock.heldSize / 2
            dock.settleAnim = false
            dock.settleT = 0
            dock.settleAnim = true
            settleGo.restart()

            dock.settling = true
            dock.lastDragged = dock.lifted ? dock.dragIndex : dock.dropIndex

            if (!dock.lifted && dock.dropIndex !== dock.dragIndex) {
                const next = dock.apps.slice()
                const item = next.splice(dock.dragIndex, 1)[0]
                next.splice(dock.dropIndex, 0, item)

                if (dock.dragIndex < dock.splitAt && dock.dropIndex >= dock.splitAt)
                    dock.splitAt -= 1
                else if (dock.dragIndex >= dock.splitAt && dock.dropIndex < dock.splitAt)
                    dock.splitAt += 1

                dock.apps = next

                Apps.saveOrder(next.map(a => a.id))
            }

            const rx = dock.mainOf(e.x, e.y) - originMain
            const ry = dock.crossOf(e.x, e.y)
                     - dock.crossOf(plate.x, plate.y)
            const inside = ry >= dock.pad - Tokens.size.dockEnterLead
                        && ry <= plate.height
                        && rx >= 0 && rx <= dock.plateWidth

            dock.cursor = rx
            dock.active = inside
            dock.lifted = false
            dock.liftT = 0
            dock.dragIndex = -1
            dock.dropIndex = -1
            settleOff.restart()
        }

        onExited: {
            if (menu.open) { menuLeave.restart(); return }
            if (dock.dragIndex < 0) dock.active = false
            hoverClear.stop()
            dock.hoverIndex = -1
        }

        Timer {
            id: menuLeave
            interval: Tokens.size.menuLeaveDelay
            onTriggered: if (menu.open) menu.open = false
        }

        Timer {
            id: hoverClear
            interval: Tokens.size.dockTipGrace
            onTriggered: dock.hoverIndex = -1
        }
    }
}
