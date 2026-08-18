import QtQuick
import Aurora.Design

Item {
    id: root

    property bool checked: false
    signal toggled(bool v)

    implicitWidth:  Tokens.size.toggleW
    implicitHeight: Tokens.size.toggleH

    opacity: enabled ? 1.0 : 0.4

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Tokens.color.accent : Tokens.color.toggleOff

        Behavior on color { ColorAnimation { duration: Tokens.motion.state } }
    }

    Rectangle {
        id: knob
        width:  Tokens.size.toggleH - Tokens.size.toggleInset * 2
        height: width
        radius: width / 2
        color: Tokens.color.toggleKnob
        antialiasing: true

        y: Tokens.size.toggleInset
        x: root.checked ? root.width - width - Tokens.size.toggleInset
                        : Tokens.size.toggleInset

        Behavior on x {
            NumberAnimation {
                duration: Tokens.motion.state
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.width: Tokens.size.hairline
            border.color: Tokens.color.toggleKnobRim
        }
    }

    TapHandler {
        onTapped: root.toggled(!root.checked)
    }
}
