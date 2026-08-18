import QtQuick
import Aurora.Design

Item {
    id: root

    property real from: 0
    property real to: 1
    property real value: 0
    property int  steps: 0

    signal moved(real v)

    implicitWidth: 200
    implicitHeight: Tokens.size.sliderH

    opacity: enabled ? 1.0 : 0.4

    readonly property real span: to - from
    readonly property real ratio:
        span <= 0 ? 0 : Math.max(0, Math.min(1, (value - from) / span))

    readonly property int knob: Tokens.size.sliderKnob
    readonly property real travel: width - knob

    function valueAt(px) {
        let r = Math.max(0, Math.min(1, (px - knob / 2) / Math.max(1, travel)))
        let v = from + r * span
        if (steps > 1) {
            const s = span / (steps - 1)
            v = from + Math.round((v - from) / s) * s
        }
        return v
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: parent.width
        height: Tokens.size.sliderTrackH
        radius: height / 2
        color: Tokens.color.sliderTrack

        Rectangle {
            width: Math.max(parent.radius * 2,
                            root.knob / 2 + root.ratio * root.travel)
            height: parent.height
            radius: parent.radius
            color: Tokens.color.accent
        }
    }

    Rectangle {
        id: handle
        width: root.knob
        height: root.knob
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.ratio * root.travel
        color: Tokens.color.sliderKnob
        border.width: 1
        border.color: Tokens.color.sliderKnobBorder

        Behavior on x {
            enabled: !area.pressed
            NumberAnimation { duration: Tokens.motion.hover; easing.type: Easing.OutCubic }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.enabled
        preventStealing: true

        onPressed: e => root.moved(root.valueAt(e.x))
        onPositionChanged: e => { if (pressed) root.moved(root.valueAt(e.x)) }
    }
}
