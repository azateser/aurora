import QtQuick
import Aurora.Design

Item {
    id: root

    property string label: ""
    property bool showSeparator: true
    default property alias content: holder.data

    implicitHeight: Tokens.size.rowH

    Text {
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
        }
        text: root.label
        color: Tokens.color.text
        font {
            family:    Tokens.font.pick(Tokens.font.body)
            pixelSize: Tokens.font.body
            letterSpacing: Tokens.font.tracking(Tokens.font.body)
        }
    }

    Item {
        id: holder
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        width:  childrenRect.width
        height: childrenRect.height
    }

    Rectangle {
        visible: root.showSeparator
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: Tokens.size.hairline
        color: Tokens.color.menuSeparator
    }
}
