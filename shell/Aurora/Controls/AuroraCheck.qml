import QtQuick
import Aurora.Design

Item {
    id: root

    property bool checked: false
    property string text: ""

    signal toggled(bool v)

    implicitHeight: Tokens.size.checkH
    implicitWidth: box.width + (text ? label.width + Tokens.space.sm : 0)

    Rectangle {
        id: box
        width: Tokens.size.checkBox
        height: Tokens.size.checkBox
        radius: Tokens.size.checkRadius
        anchors.verticalCenter: parent.verticalCenter

        color: root.checked ? Tokens.color.accent : Tokens.color.sliderKnob
        border.width: 1
        border.color: root.checked ? Tokens.color.accent
                                   : Tokens.color.sliderKnobBorder

        Behavior on color { ColorAnimation { duration: Tokens.motion.fade } }

        Canvas {
            anchors.fill: parent
            opacity: root.checked ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Tokens.motion.fade } }

            onPaint: {
                const c = getContext("2d")
                c.reset()
                c.strokeStyle = "#ffffff"
                c.lineWidth = 1.8
                c.lineCap = "round"
                c.lineJoin = "round"
                c.beginPath()
                c.moveTo(width * 0.26, height * 0.52)
                c.lineTo(width * 0.44, height * 0.70)
                c.lineTo(width * 0.75, height * 0.32)
                c.stroke()
            }
        }
    }

    Text {
        id: label
        anchors { left: box.right; leftMargin: Tokens.space.sm
                  verticalCenter: parent.verticalCenter }
        text: root.text
        visible: root.text !== ""
        color: Tokens.color.text
        font {
            family:    Tokens.font.pick(Tokens.font.body)
            pixelSize: Tokens.font.body
            letterSpacing: Tokens.font.tracking(Tokens.font.body)
            weight:    Tokens.font.weightRegular
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.toggled(!root.checked)
    }
}
