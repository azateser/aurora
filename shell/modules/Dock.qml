import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Wayland._BackgroundEffect
import QtQuick.Shapes
import Aurora.Design
import Aurora.Services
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

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: dock.padY * 2 + base + Tokens.size.dockBottomGap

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
    }

    readonly property int iconMax: Settings.dockIconMax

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
            readonly property bool live: dock.dragIndex < 0 && 0 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(0) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(0, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(0, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 1 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(1) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(1, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(1, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 2 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(2) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(2, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(2, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 3 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(3) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(3, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(3, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 4 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(4) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(4, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(4, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 5 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(5) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(5, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(5, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 6 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(6) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(6, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(6, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 7 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(7) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(7, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(7, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 8 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(8) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(8, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(8, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 9 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(9) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(9, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(9, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 10 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(10) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(10, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(10, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 11 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(11) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(11, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(11, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 12 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(12) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(12, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(12, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 13 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(13) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(13, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(13, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 14 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(14) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(14, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(14, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 15 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(15) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(15, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(15, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 16 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(16) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(16, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(16, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 17 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(17) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(17, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(17, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 18 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(18) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(18, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(18, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 19 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(19) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(19, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(19, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 20 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(20) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(20, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(20, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 21 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(21) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(21, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(21, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 22 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(22) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(22, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(22, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }
        Region {
            readonly property bool live: dock.dragIndex < 0 && 23 < dock.apps.length
            readonly property real sz: live ? dock.drawSize(23) : 0
            x: live ? (dock.vert ? dock.maskCross(sz) : dock.maskMain(23, sz)) : 0
            y: live ? (dock.vert ? dock.maskMain(23, sz) : dock.maskCross(sz)) : 0
            width:  sz
            height: sz
        }

        Region {
            x: 0
            y: dock.dragIndex >= 0 ? 0 : dock.height
            width:  dock.dragIndex >= 0 ? dock.width : 0
            height: dock.dragIndex >= 0 ? dock.height : 0
        }
    }

    readonly property int menuRoom:
        Tokens.size.menuMaxRows * Tokens.size.menuRowHeight
      + Tokens.size.menuPadY * 2 + Tokens.size.menuGap
      + dock.padY * 2 + dock.base
      + Tokens.size.dockBottomGap + Tokens.space.xl

    readonly property int thickness: Math.max(
        dock.iconMax + Tokens.size.dockHoverSlack
      + Tokens.size.dockLiftRoom + Tokens.space.xl,
        dock.menuRoom)

    implicitHeight: dock.vert ? 0 : dock.thickness
    implicitWidth:  dock.vert ? dock.thickness : 0

    property var apps: Apps.model
    readonly property int splitAt: Apps.splitAt

    readonly property int  base: Settings.dockSize
    readonly property int  gap:  Math.round(Tokens.size.dockGapK * Math.sqrt(base))
    readonly property int  pad:  Math.round(Tokens.size.dockPadK * Math.sqrt(base))
    readonly property bool hasSplit: splitAt > 0 && splitAt < apps.length
    readonly property int  splitGap:
        hasSplit ? Math.round(Tokens.size.dockSplitGapK * Math.sqrt(base)) : 0
    readonly property real maxScale: dock.iconMax / dock.base
    readonly property real reach: (base + gap) * Tokens.size.dockReachIcons
    readonly property int  padY: Math.round(Tokens.size.dockPadYK * Math.sqrt(base))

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

    function openMenu(i) {
        if (i < 0 || i >= apps.length) return
        menuIndex = i
        const app = apps[i]
        const running = Apps.isRunning(app)

        const opts = [
            { label: "Dock'ta Tut", kind: "item",
              checked: !app.temporary && Apps.isPinned(app), act: "pin" },
            { label: "Oturum Açılışında Aç", kind: "item",
              checked: Apps.isAutostart(app), act: "autostart" },
            { label: "Dosya Yöneticisinde Göster", kind: "item",
              act: "reveal" }
        ]

        if (app.cls === "aurora.trash") {
            menu.model = [
                { label: "Aç", kind: "item", act: "open" },
                { label: "Çöp Kutusunu Boşalt", kind: "item",
                  act: "emptytrash", enabled: Apps.trashFull }
            ]
            showMenuAt(i)
            return
        }

        const items = []

        if (AuroraApps.isAurora(app.id)) {
            items.push({ label: "Aurora Ayarları", kind: "item", act: "aurora" })
            items.push({ kind: "separator" })
        }

        if (running) {
            items.push({ label: "Tüm Pencereleri Göster", kind: "item",
                         act: "showall" })
            items.push({ kind: "separator" })
            items.push({ label: "Seçenekler", kind: "item", submenu: opts })
            items.push({ kind: "separator" })
            items.push({ label: "Gizle", kind: "item", act: "hide" })
            items.push({ label: "Çık",   kind: "item", act: "quit" })
        } else if (Apps.isLaunching(app)) {
            items.push({ label: "Seçenekler", kind: "item", submenu: opts })
            items.push({ kind: "separator" })
            items.push({ label: "Çık", kind: "item", act: "quit" })
        } else {
            items.push({ label: "Aç", kind: "item", act: "open" })
            items.push({ label: "Son Kullanılanlar", kind: "item",
                         enabled: false })
            items.push({ kind: "separator" })
            items.push({ label: "Seçenekler", kind: "item", submenu: opts })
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

        const sz = dock.sizeOf(i)

        if (dock.vert) {
            const cy = plate.y + centerOf(order(i))
            menu.anchorX = dock.atLeft
                ? plate.x + plate.width + Tokens.size.menuGap
                : plate.x - Tokens.size.menuGap
            menu.anchorBottom = cy + Tokens.size.menuArrowX
        } else {
            const realCenter = plate.x + centerOf(order(i))
            menu.anchorX = realCenter - Tokens.size.menuArrowX
            const iconTop = dock.atTop
                ? plate.y + dock.padY + sz + Tokens.size.menuGap
                : plate.y + dock.pad + dock.base - sz - Tokens.size.menuGap
            menu.anchorBottom = iconTop
        }
        menu.open = true
    }

    function runMenuAction(entry) {
        if (menuIndex < 0 || !entry || !entry.act) return
        const app = apps[menuIndex]

        switch (entry.act) {
            case "pin":
                if (app.temporary) Apps.addToDock(app.id)
                else Apps.togglePinned(app)
                break
            case "autostart": Apps.toggleAutostart(app); break
            case "reveal":    Apps.showInFiles(app);     break
            case "hide":      Apps.hideApp(app);         break
            case "quit":
                if (Apps.isLaunching(app)) Apps.cancelLaunch(app)
                Apps.quitApp(app)
                if (dock.bounceIndex === menuIndex) dock.bounceIndex = -1
                break
            case "showall":   Apps.showAllWindows(app);   break
            case "aurora":    AuroraApps.open(app.id);    break
            case "emptytrash": Apps.emptyTrash();          break

            case "open":
                if (Apps.activate(app)) menuIndex >= 0
                                        && (dock.bounceIndex = menuIndex)
                break
        }
    }

    property real ease: 0
    Behavior on ease {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    onActiveChanged: ease = active ? 1 : 0

    function scaleAt(i) {
        if (ease <= 0.001) return 1.0

        const d = Math.abs(cursor - homeCenter(i))
        if (d >= reach) return 1.0
        const raw = (1 - Math.cos((1 - d / reach) * Math.PI)) / 2
        return 1.0 + (maxScale - 1.0) * Math.pow(raw, Tokens.size.dockCurve) * ease
    }

    readonly property var layout: {
        dragHome; liftT; cursor; ease
        const n = apps.length
        const sizes = new Array(n)
        const centers = new Array(n)
        let run = 0

        const src = new Array(n)
        for (let i = 0; i < n; i++) {
            sizes[i] = base * scaleAt(i)
            const o = Math.max(0, Math.min(n - 1, order(i)))
            if (src[o] === undefined) src[o] = i
        }
        let free = 0
        for (let i = 0; i < n; i++) {
            if (src.indexOf(i) >= 0) continue
            while (src[free] !== undefined) free++
            src[free] = i
        }

        for (let s = 0; s < n; s++) {
            const i = src[s]
            const gone = (dragIndex >= 0 && i === dragIndex)
            const own = gone ? heldSize : drawSize(i)

            centers[s] = homeCenter(s) + run + (own - base) / 2

            run += gone ? (own - base) * (1 - liftT) : (own - base)
            if (gone) run -= liftT * (base + gap)
        }

        const first = homeCenter(0)
        const last  = homeCenter(n - 1)
        const t = Math.max(0, Math.min(1, (cursor - first) / (last - first)))

        return { sizes: sizes, centers: centers, total: run, anchor: run * t }
    }

    function centerOf(i) { return layout.centers[i] }
    function sizeOf(i)   { return layout.sizes[i] }

    function drawSize(i) {
        const h = base * scaleAt(i)
        if (dragIndex < 0 || liftT <= 0.001 || i === dragIndex) return h

        const p = (i < dragIndex) ? i : i - 1

        const step = base + gap
        const c = pad + p * step + base / 2
        const d = Math.max(0, Math.abs(dragHome - c) - step / 2)
        const w = (d >= reach) ? base
                : base * (1.0 + (maxScale - 1.0)
                  * Math.pow((1 - Math.cos((1 - d / reach) * Math.PI)) / 2,
                             Tokens.size.dockCurve) * ease)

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

    property int  bounceIndex: -1

    property int  pressedIndex: -1

    property int  dropTarget: -1

    Timer {
        id: bounceTimeout
        interval: Tokens.size.dockBounceTimeout
        onTriggered: dock.bounceIndex = -1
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
        if (lifted) return i
        if (i === dragIndex) return dropIndex

        const p = (i < dragIndex) ? i : i - 1
        return (p < dropIndex) ? p : p + 1
    }

    Item {
        id: plate

        readonly property real mainLen: dock.plateWidth + dock.layout.total
                                      - dock.liftT * (dock.base + dock.gap)
        readonly property real crossLen: dock.padY * 2 + dock.base

        width:  dock.vert ? crossLen : mainLen
        height: dock.vert ? mainLen  : crossLen

        x: dock.vert
             ? (dock.atLeft ? Tokens.size.dockBottomGap
                            : dock.width - plate.width - Tokens.size.dockBottomGap)
             : (dock.width - plate.width) / 2
        y: dock.vert
             ? (dock.height - plate.height) / 2
             : (dock.atTop ? Tokens.size.dockBottomGap
                           : dock.height - plate.height - Tokens.size.dockBottomGap)

        Item {
            anchors.fill: parent

            Rectangle {
                anchors.fill: parent
                radius: dock.base * Tokens.size.dockPlateRadius
                color: Tokens.color.glass
            }

            Rectangle {
                anchors.fill: parent
                radius: dock.base * Tokens.size.dockPlateRadius
                color: "transparent"
                border.width: 1
                border.color: Tokens.color.glassBorder
            }
        }

        Rectangle {
            width: 1
            height: dock.base + Tokens.size.dockDotBand * 0.6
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
                            dock.bounceIndex = -1
                        else
                            bounceAnim.restart()
                    }
                }

                Item {
                    id: tile
                    anchors.fill: parent

                    readonly property real jump: slot.bounce * Tokens.size.dockBounce
                    readonly property bool near: dock.atTop || dock.atLeft

                    anchors.leftMargin:   dock.vert ? (near ?  jump : -jump) : 0
                    anchors.rightMargin:  dock.vert ? (near ? -jump :  jump) : 0
                    anchors.topMargin:    dock.vert ? 0 : (near ?  jump : -jump)
                    anchors.bottomMargin: dock.vert ? 0 : (near ? -jump :  jump)

                    readonly property bool bare:
                        slot.modelData.macIcon === true

                    scale: dock.dropTarget === slot.index ? 1.12 : 1.0
                    Behavior on scale {
                        NumberAnimation { duration: 120
                                          easing.type: Easing.OutCubic }
                    }

                    Image {
                        anchors.fill: parent
                        visible: !tile.bare
                        source: Apps.blankIcon
                        sourceSize.width: 256
                        sourceSize.height: 256
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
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
                        mipmap: true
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

                    Rectangle {
                        anchors.fill: parent
                        radius: width * Tokens.size.dockIconRadius
                        color: Tokens.color.iconPress
                        opacity: slot.pressed ? 1 : 0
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
                    visible: Apps.isRunning(slot.modelData) && !slot.held
                    width:  Tokens.size.dockDot
                    height: Tokens.size.dockDot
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

        width:  text.implicitWidth + Tokens.space.md * 2
        height: text.implicitHeight + Tokens.space.sm * 2 + arrowH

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
            readonly property real r: Tokens.radius.md
            readonly property real aw: tip.arrowH * 2
            readonly property real ah: tip.arrowH
            readonly property real ax: (w - aw) / 2

            ShapePath {
                strokeWidth: 1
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
            color: Tokens.color.text
            font {
                family:    Tokens.font.pick(Tokens.font.body)
                pixelSize: Tokens.font.body
                letterSpacing: Tokens.font.tracking(Tokens.font.body)
                weight:    Tokens.font.weightMedium
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        readonly property real originMain: dock.vert
            ? (dock.height - dock.plateWidth) / 2
            : (dock.width  - dock.plateWidth) / 2

        property real pressX: 0
        property real pressY: 0
        property int  candidate: -1

        function slotAt(lx, ly) {
            const near = dock.atTop || dock.atLeft
            for (let i = 0; i < dock.apps.length; i++) {
                const sz = dock.sizeOf(i)
                const c  = dock.centerOf(dock.order(i))
                const lo = near ? dock.padY : dock.pad + dock.base - sz
                const hi = near ? dock.padY + sz : dock.pad + dock.base
                if (lx >= c - sz / 2 && lx <= c + sz / 2
                 && ly >= lo && ly <= hi) return i
            }
            return -1
        }

        onPressed: (e) => {
            const lx = dock.mainOf(e.x, e.y)
                     - dock.crossOf(plate.y, plate.x)
            const ly = dock.crossOf(e.x, e.y)
                     - dock.crossOf(plate.x, plate.y)
            const hit = slotAt(lx, ly)

            if (e.button === Qt.RightButton) {
                if (hit >= 0) dock.openMenu(hit)
                else menu.open = false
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
                                    - dock.sizeOf(candidate) / 2)
                dock.heldSize = dock.sizeOf(candidate)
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

            if (menu.open) return

            const near = dock.atTop || dock.atLeft
            const thick = dock.crossOf(plate.width, plate.height)

            const lo = near
                ? 0 - Tokens.size.dockEnterLead
                : (dock.active ? dock.pad + dock.base - dock.iconMax
                               : dock.pad - Tokens.size.dockEnterLead)
            const hi = near
                ? (dock.active ? dock.iconMax + Tokens.size.dockEnterLead
                               : thick + Tokens.size.dockEnterLead)
                : thick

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
            dock.pressedIndex = -1

            if (dock.dragIndex < 0) {
                const hit = candidate
                candidate = -1
                pressX = 0
                pressY = 0
                if (hit >= 0) {
                    const item = dock.apps[hit]
                    if (Apps.activate(item)) dock.bounceIndex = hit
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
            if (menu.open) return
            if (dock.dragIndex < 0) dock.active = false
            hoverClear.stop()
            dock.hoverIndex = -1
        }

        Timer {
            id: hoverClear
            interval: Tokens.size.dockTipGrace
            onTriggered: dock.hoverIndex = -1
        }
    }
}
