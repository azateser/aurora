import QtQuick
import Quickshell
import QtQuick.Effects
import QtQuick.Window
import Aurora.Design
import Aurora.Controls
import Aurora.Services
import "panes"

FloatingWindow {
    id: win

    property string pane: "desktop-dock"
    property var history: []

    function show() {
        win.visible = true
        chrome.undecorate()
    }

    function go(id) {
        if (id === win.pane) return
        win.history = win.history.concat([win.pane])
        win.pane = id
    }

    function back() {
        if (win.history.length === 0) return
        const h = win.history.slice()
        win.pane = h.pop()
        win.history = h
    }

    Component.onCompleted:
        AuroraApps.register("aurora-settings", () => win.show())

    visible: false

    title: I18n.tr("settings.title")
    readonly property int bleed: Tokens.size.windowShadowBleed

    implicitWidth:  Tokens.size.setWindowW + bleed * 2
    implicitHeight: Tokens.size.setWindowH + bleed * 2
    minimumSize.width:  Tokens.size.setWindowW + bleed * 2
    maximumSize.width:  Tokens.size.setWindowW + bleed * 2
    minimumSize.height: Tokens.size.setWindowMinH + bleed * 2
    color: "transparent"

    readonly property var sections: [
        [ { id: "desktop-dock", name: I18n.tr("settings.desktopDock"), glyph: "dock", ready: true } ],
        [ { id: "appearance", name: I18n.tr("settings.appearance"),      glyph: "look",  ready: false },
          { id: "wallpaper",  name: I18n.tr("settings.wallpaper"), glyph: "wall",  ready: false },
          { id: "display",    name: I18n.tr("settings.displays"),     glyph: "disp",  ready: false } ],
        [ { id: "general",    name: I18n.tr("settings.general"),        glyph: "gear",  ready: false } ]
    ]

    function paneTitle(id) {
        for (let g = 0; g < sections.length; g++)
            for (let i = 0; i < sections[g].length; i++)
                if (sections[g][i].id === id) return sections[g][i].name
        return ""
    }

    WindowChrome { id: chrome; window: win }

    Item {
        id: frameMask
        anchors.fill: frame
        visible: false
        layer.enabled: true
        layer.smooth: true

        Rectangle {
            anchors.fill: parent
            radius: Tokens.size.windowRadius
            color: "#ffffff"
            antialiasing: true
        }
    }

    Rectangle {
        anchors.fill: frame
        radius: frame.radius
        color: Tokens.color.setBody

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            blurMax: 64
            shadowBlur: 1.0
            shadowVerticalOffset: chrome.focused
                ? Tokens.size.windowShadowYOn : Tokens.size.windowShadowYOff
            shadowOpacity: chrome.focused
                ? Tokens.size.windowShadowOpacityOn
                : Tokens.size.windowShadowOpacityOff
            shadowColor: "#000000"
        }
    }

    property alias overlay: overlayLayer

    Rectangle {
        id: frame
        anchors.fill: parent
        anchors.margins: win.bleed
        radius: Tokens.size.windowRadius
        color: "transparent"

        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: frameMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Binding {
            target: chrome
            property: "focused"
            value: frame.Window.active
        }

        Rectangle {
            id: sidebar
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            width: Tokens.size.setSidebarW
            color: Tokens.color.setSidebar

            Rectangle {
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
                width: 1
                color: Tokens.color.separator
            }

            TrafficLights {
                id: lights
                anchors {
                    left: parent.left
                    leftMargin: Tokens.size.trafficInset
                    top: parent.top
                    topMargin: Tokens.size.trafficInset
                }
                active: chrome.focused
                onCloseClicked:    win.visible = false
                onMinimizeClicked: win.minimized = true
                onZoomClicked:     win.maximized = !win.maximized
            }

            Item {
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: Tokens.size.trafficInset + Tokens.size.trafficDot
                z: -1
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemMove()
                }
            }

            SearchField {
                id: search
                anchors {
                    left: parent.left;   leftMargin:  Tokens.space.md
                    right: parent.right; rightMargin: Tokens.space.md
                    top: lights.bottom;  topMargin:   Tokens.space.md
                }
            }

            Flickable {
                anchors {
                    left: parent.left;   right: parent.right
                    top: search.bottom;  topMargin: Tokens.space.md
                    bottom: parent.bottom
                }
                contentWidth: width
                contentHeight: navCol.implicitHeight + Tokens.space.md
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: navCol
                    anchors {
                        left: parent.left;   leftMargin:  Tokens.space.sm
                        right: parent.right; rightMargin: Tokens.space.sm
                        top: parent.top
                    }
                    spacing: Tokens.space.md

                    Repeater {
                        model: win.sections

                        Column {
                            id: sectionCol
                            required property var modelData
                            width: parent.width
                            spacing: 1

                            Repeater {
                                model: sectionCol.modelData

                                Rectangle {
                                    id: row
                                    required property var modelData

                                    width: parent.width
                                    height: Tokens.size.setRowH
                                    radius: Tokens.size.setRowRadius

                                    readonly property bool current: win.pane === row.modelData.id

                                    color: row.current
                                             ? (chrome.focused ? Tokens.color.setRowActive
                                                               : Tokens.color.setRowActiveOff)
                                         : hover.hovered ? Tokens.color.setRowHover
                                                         : "transparent"

                                    Behavior on color { ColorAnimation { duration: Tokens.motion.hover } }

                                    NavGlyph {
                                        id: glyph
                                        anchors {
                                            left: parent.left
                                            leftMargin: Tokens.space.sm
                                            verticalCenter: parent.verticalCenter
                                        }
                                        kind: row.modelData.glyph
                                        active: row.current && chrome.focused
                                    }

                                    Text {
                                        anchors {
                                            left: glyph.right
                                            leftMargin: Tokens.space.sm
                                            right: parent.right
                                            rightMargin: Tokens.space.sm
                                            verticalCenter: parent.verticalCenter
                                        }
                                        elide: Text.ElideRight
                                        text: row.modelData.name
                                        color: row.current
                                                 ? (chrome.focused ? "#ffffff" : Tokens.color.text)
                                             : row.modelData.ready ? Tokens.color.text
                                                                   : Tokens.color.textTertiary
                                        font {
                                            family:    Tokens.font.pick(Tokens.font.body)
                                            pixelSize: Tokens.font.body
                                            letterSpacing: Tokens.font.tracking(Tokens.font.body)
                                        }
                                    }

                                    HoverHandler { id: hover }
                                    TapHandler {
                                        onTapped: if (row.modelData.ready) win.go(row.modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Item {
            anchors {
                left: sidebar.right; right: parent.right
                top: parent.top;     bottom: parent.bottom
            }

            Rectangle {
                id: toolbar
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: Tokens.size.titleBarHeight
                color: Tokens.color.toolbarBg

                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemMove()
                }

                NavPill {
                    id: navPill
                    anchors {
                        left: parent.left; leftMargin: Tokens.space.lg
                        verticalCenter: parent.verticalCenter
                    }
                    backOn: win.history.length > 0
                    fwdOn: false
                    onBackTapped: win.back()
                }

                Text {
                    anchors {
                        left: navPill.right; leftMargin: Tokens.space.lg
                        verticalCenter: parent.verticalCenter
                    }
                    text: win.paneTitle(win.pane)
                    color: Tokens.color.text
                    font {
                        family:    Tokens.font.pick(Tokens.font.title)
                        pixelSize: Tokens.font.title
                        letterSpacing: Tokens.font.tracking(Tokens.font.title)
                        weight:    Tokens.font.weightSemibold
                    }
                }
            }

            Loader {
                anchors {
                    left: parent.left;  right: parent.right
                    top: toolbar.bottom; bottom: parent.bottom
                }
                clip: true
                sourceComponent: win.pane === "desktop-dock" ? dockPane : null
                Component { id: dockPane; DesktopDockPane { overlay: overlayLayer } }
            }
        }

        Item {
            id: overlayLayer
            anchors.fill: parent
            z: 1000
        }
    }
}
