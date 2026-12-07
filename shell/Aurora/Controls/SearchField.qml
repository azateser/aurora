import QtQuick
import Aurora.Design
import Aurora.Services

Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: I18n.tr("common.search")

    implicitHeight: Tokens.size.searchHeight
    radius: height / 2
    color: Tokens.color.searchBg
    border.width: 1
    border.color: input.activeFocus ? Tokens.color.accent
                                    : Tokens.color.searchBorder

    Canvas {
        id: glass
        width: Tokens.size.searchGlass; height: Tokens.size.searchGlass
        anchors { left: parent.left; leftMargin: Tokens.space.sm
                  verticalCenter: parent.verticalCenter }

        onPaint: {
            const c = getContext("2d")
            c.reset()
            c.strokeStyle = Tokens.color.textTertiary
            c.lineWidth = 1.4
            c.lineCap = "round"
            c.beginPath()
            c.arc(width * 0.42, height * 0.42, width * 0.30, 0, Math.PI * 2)
            c.moveTo(width * 0.64, height * 0.64)
            c.lineTo(width * 0.92, height * 0.92)
            c.stroke()
        }
    }

    TextInput {
        id: input
        anchors {
            left: glass.right; leftMargin: Tokens.space.xs
            right: parent.right; rightMargin: Tokens.space.sm
            verticalCenter: parent.verticalCenter
        }
        clip: true
        color: Tokens.color.text
        selectionColor: Tokens.color.accent
        selectedTextColor: "#ffffff"
        font {
            family:    Tokens.font.pick(Tokens.font.body)
            pixelSize: Tokens.font.body
            letterSpacing: Tokens.font.tracking(Tokens.font.body)
        }

        Text {
            anchors.fill: parent
            visible: input.text === "" && !input.activeFocus
            text: root.placeholder
            color: Tokens.color.textTertiary
            verticalAlignment: Text.AlignVCenter
            font {
                family:    Tokens.font.pick(Tokens.font.body)
                pixelSize: Tokens.font.body
                letterSpacing: Tokens.font.tracking(Tokens.font.body)
            }
        }
    }
}
