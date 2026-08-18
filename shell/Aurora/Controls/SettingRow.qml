import QtQuick
import Aurora.Design

Item {
    id: root

    property string label: ""
    default property alias content: holder.data

    implicitHeight: Math.max(24, holder.childrenRect.height)

    Text {
        id: caption
        width: Tokens.size.setLabelWidth
        anchors { left: parent.left; top: parent.top; topMargin: 3 }
        text: root.label
        horizontalAlignment: Text.AlignRight
        color: Tokens.color.text
        font {
            family:    Tokens.font.pick(Tokens.font.body)
            pixelSize: Tokens.font.body
            letterSpacing: Tokens.font.tracking(Tokens.font.body)
            weight:    Tokens.font.weightRegular
        }
    }

    Item {
        id: holder
        anchors {
            left: caption.right
            leftMargin: Tokens.space.lg
            right: parent.right
            top: parent.top
        }
        height: childrenRect.height
    }
}
