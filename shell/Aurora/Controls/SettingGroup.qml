import QtQuick
import Aurora.Design

Rectangle {
    id: root

    property string title: ""
    default property alias content: col.data

    color: Tokens.color.setCard
    radius: Tokens.size.setCardRadius
    border.width: 1
    border.color: Tokens.color.setCardBorder

    implicitHeight: col.implicitHeight + Tokens.space.lg * 2

    Column {
        id: col
        anchors {
            left: parent.left;  leftMargin:  Tokens.space.lg
            right: parent.right; rightMargin: Tokens.space.lg
            top: parent.top;     topMargin:   Tokens.space.lg
        }
        spacing: Tokens.space.md
    }
}
