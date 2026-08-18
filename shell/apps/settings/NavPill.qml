import QtQuick
import Aurora.Design

Rectangle {
    id: root

    property bool backOn: false
    property bool fwdOn: false

    signal backTapped()
    signal fwdTapped()

    width:  Tokens.size.navPillW
    height: Tokens.size.navPillH
    radius: height / 2
    color: Tokens.color.navPill
    border.width: 1
    border.color: Tokens.color.navPillBorder

    Row {
        anchors.fill: parent

        NavArrow {
            width: parent.width / 2
            height: parent.height
            on: root.backOn
            onTapped: root.backTapped()
        }

        NavArrow {
            width: parent.width / 2
            height: parent.height
            on: root.fwdOn
            forward: true
            onTapped: root.fwdTapped()
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 1
        height: parent.height * 0.46
        color: Tokens.color.separator
    }
}
