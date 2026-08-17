import QtQuick
import Quickshell
import Quickshell.Wayland
import Aurora.Design

PanelWindow {
    id: dock

    anchors { bottom: true; left: true; right: true }
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: 0

    implicitHeight: Tokens.size.dockIconMax + Tokens.size.dockHoverSlack
                  + Tokens.size.dockLiftRoom + Tokens.space.xl

    property var apps: [
        { name: "Finder",   tint: "#1e88e5", running: true  },
        { name: "Safari",   tint: "#0a84ff", running: true  },
        { name: "Mail",     tint: "#1d6ef5", running: true  },
        { name: "Mesajlar", tint: "#30d158", running: true  },
        { name: "Takvim",   tint: "#ff453a", running: false },
        { name: "Notlar",   tint: "#ffd60a", running: false },
        { name: "Haritalar",tint: "#34c759", running: false },
        { name: "Fotoğraf", tint: "#ff9f0a", running: true  },
        { name: "Müzik",    tint: "#e91e63", running: false },
        { name: "Terminal", tint: "#37474f", running: true  },
        { name: "Kod",      tint: "#0288d1", running: false },
        { name: "Ayarlar",  tint: "#607d8b", running: false },
        { name: "İndirilenler", tint: "#8e8e93", running: false },
        { name: "Çöp",      tint: "#6d6d70", running: false }
    ]

    property int splitAt: 12

    readonly property int  base: Tokens.size.dockIcon
    readonly property int  gap:  Tokens.size.dockGap
    readonly property int  pad:  Tokens.size.dockPadding
    readonly property int  splitGap: Tokens.size.dockSplitGap
    readonly property real maxScale: Tokens.size.dockIconMax / Tokens.size.dockIcon
    readonly property real reach: Tokens.size.dockReach

    readonly property real plateWidth:
        apps.length * base + (apps.length - 1) * gap + pad * 2 + splitGap

    function homeX(i) {
        return pad + i * (base + gap) + (i >= splitAt ? splitGap : 0)
    }
    function homeCenter(i) { return homeX(i) + base / 2 }

    property real cursor: 0
    property bool active: false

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

        // Yuva -> kaynak ikon eşlemesi. order() her ikonu tek bir yuvaya
        // gönderir; yine de çakışmaya karşı boş yuvalar sırayla doldurulur.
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

        // Yuvaları soldan sağa, oradaki ikonun gerçek boyutuyla yerleştir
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

    // Görünen boyut. Dock dışına çıkarılmış ikonun bıraktığı sınıra
    // eşit uzaklıktaki komşular aynı boyda olur; liftT ile hover
    // dalgasından bu düzene yumuşak geçilir. Yerleşimi etkilemez.
    function drawSize(i) {
        const h = base * scaleAt(i)
        if (dragIndex < 0 || liftT <= 0.001 || i === dragIndex) return h

        // Sürüklenen çıkarıldığında kalan listedeki sıra numarası
        const p = (i < dragIndex) ? i : i - 1

        // Dalga merkezi sürüklenen ikonun gerçek konumu — hover'daki
        // gibi sürekli. Komşu merkezine uzaklıktan yarım adım düşülür ki
        // sürüklenen iki ikonun ortasındayken ikisi de eşit kalsın.
        const step = base + gap
        const c = pad + p * step + base / 2
        const d = Math.max(0, Math.abs(dragHome - c) - step / 2)
        const w = (d >= reach) ? base
                : base * (1.0 + (maxScale - 1.0)
                  * Math.pow((1 - Math.cos((1 - d / reach) * Math.PI)) / 2,
                             Tokens.size.dockCurve) * ease)

        return h + (w - h) * liftT
    }

    // ── Sürükleme durumu ─────────────────────────────────────────
    property int  dragIndex: -1     // sürüklenen ikonun ham indeksi
    property int  dropIndex: -1     // gideceği yuva
    property real dragScreenX: 0    // ikon merkezi (pencere koordinatı)
    property real dragCY: 0         // ikon merkezi (plate, dikey)
    property real dragHome: 0       // ikon merkezi (sabit referans)
    property real grabDX: 0         // kavrama ofseti
    property real grabDY: 0
    property real heldSize: base    // tutulduğu andaki boyut
    property bool lifted: false     // dock dışına çıkarıldı mı

    // ── Bırakma (settle) ─────────────────────────────────────────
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

        width:  dock.plateWidth + dock.layout.total
                - dock.liftT * (dock.base + dock.gap)
        height: dock.pad + dock.base + Tokens.size.dockDotBand

        anchors.bottom: parent.bottom
        anchors.bottomMargin: Tokens.size.dockBottomGap
        x: (dock.width - dock.plateWidth) / 2 - dock.layout.anchor

        Rectangle {
            anchors.fill: parent
            radius: dock.base * Tokens.size.dockPlateRadius
            color: Tokens.color.glass
            border.width: 1
            border.color: Tokens.color.glassBorder
        }

        Rectangle {
            width: 1
            height: dock.base * 0.82
            x: {
                const i = dock.splitAt
                const a = dock.centerOf(i - 1) + dock.sizeOf(i - 1) / 2
                const b = dock.centerOf(i) - dock.sizeOf(i) / 2
                return (a + b) / 2
            }
            y: dock.pad + (dock.base - height) / 2
            color: Tokens.color.separator
        }

        Repeater {
            id: icons
            model: dock.apps

            delegate: Item {
                id: slot
                required property var modelData
                required property int index

                readonly property bool held: dock.dragIndex === index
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

                x: {
                    const target = held
                        ? dock.dragScreenX - plate.x - size / 2
                        : dock.centerOf(dock.order(index)) - size / 2
                    if (!settlingMe) return target
                    return dock.settleFromX
                         + (target - dock.settleFromX) * dock.settleT
                }
                y: {
                    const target = held ? dock.dragCY - size / 2
                                        : dock.pad + dock.base - size
                    if (!settlingMe) return target
                    return dock.settleFromY
                         + (target - dock.settleFromY) * dock.settleT
                }

                Behavior on x {
                    enabled: !slot.held && dock.dragIndex >= 0
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: width * Tokens.size.dockIconRadius
                    color: slot.modelData.tint

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: "transparent"
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                    }

                    Text {
                        anchors.centerIn: parent
                        text: slot.modelData.name.charAt(0)
                        color: "white"
                        font {
                            family:    Tokens.font.family
                            pixelSize: parent.height * 0.42
                            weight:    Tokens.font.weightSemibold
                        }
                    }
                }

                // Çalışan uygulama göstergesi. İkonun çocuğu olduğu için
                // konumu her animasyonda ikonla birebir aynı kalır.
                Rectangle {
                    visible: slot.modelData.running && !slot.held
                    width:  Tokens.size.dockDot
                    height: Tokens.size.dockDot
                    radius: width / 2
                    color: Tokens.color.text
                    opacity: 0.85

                    x: (slot.width - width) / 2
                    y: slot.height + (plate.height - dock.pad - dock.base)
                       - Tokens.size.dockDotBand / 2 - height / 2
                }
            }
        }

    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton

        readonly property real originX: (dock.width - dock.plateWidth) / 2

        property real pressX: 0
        property real pressY: 0
        property int  candidate: -1

        function slotAt(lx, ly) {
            for (let i = 0; i < dock.apps.length; i++) {
                const sz = dock.sizeOf(i)
                const c  = dock.centerOf(dock.order(i))
                const top = dock.pad + dock.base - sz
                if (lx >= c - sz / 2 && lx <= c + sz / 2
                 && ly >= top && ly <= dock.pad + dock.base) return i
            }
            return -1
        }

        onPressed: (e) => {
            const lx = e.x - plate.x
            const ly = e.y - plate.y
            candidate = slotAt(lx, ly)
            if (candidate < 0) return
            pressX = e.x
            pressY = e.y
        }

        onPositionChanged: (e) => {
            const lx = e.x - originX
            const ly = e.y - plate.y

            if (candidate >= 0 && dock.dragIndex < 0
                && Math.hypot(e.x - pressX, e.y - pressY)
                   > Tokens.size.dockDragThreshold) {
                dock.grabDX = e.x - (plate.x + dock.centerOf(dock.order(candidate)))
                dock.grabDY = ly - (dock.pad + dock.base
                                    - dock.sizeOf(candidate) / 2)
                dock.heldSize = dock.sizeOf(candidate)
                dock.dropIndex = candidate
                dock.dragIndex = candidate
            }

            if (dock.dragIndex >= 0) {
                dock.dragScreenX = e.x - dock.grabDX
                dock.dragCY = ly - dock.grabDY
                dock.lifted = ly < 0

                dock.cursor = lx
                dock.active = true

                // Hedef yuva, sürüklenen ikonun merkezi kaç komşunun
                // merkezini geçtiğinden bulunur. Eşikler dinlenme
                // düzeninden alınır; order()'a bağlanırsa dropIndex
                // kendi kendini besler ve hızlı harekette ikonlar
                // aynı yuvaya düşer.
                dock.dragHome = e.x - dock.grabDX - originX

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

            const top = dock.active
                      ? dock.pad + dock.base - Tokens.size.dockIconMax
                      : dock.pad - Tokens.size.dockEnterLead

            const inside = ly >= top && ly <= plate.height
                        && lx >= 0 && lx <= dock.plateWidth

            dock.cursor = lx
            dock.active = inside
        }

        onReleased: (e) => {
            candidate = -1
            if (dock.dragIndex < 0) return

            dock.settleFromSize = dock.heldSize
            dock.settleFromX = dock.dragScreenX - plate.x - dock.heldSize / 2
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
            }

            const rx = e.x - originX
            const ry = e.y - plate.y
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

        onExited: if (dock.dragIndex < 0) dock.active = false
    }
}
