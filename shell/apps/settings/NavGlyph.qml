import QtQuick
import Quickshell
import Aurora.Design

Image {
    id: root

    property string kind: ""
    property bool active: false

    readonly property var files: ({
        "dock": "desktop-and-dock",
        "look": "appearance",
        "wall": "wallpaper",
        "disp": "displays",
        "gear": "about"
    })

    width:  Tokens.size.setIconBox
    height: Tokens.size.setIconBox

    fillMode: Image.PreserveAspectFit
    smooth: true
    mipmap: true
    sourceSize.width:  Tokens.size.setIconBox * 4
    sourceSize.height: Tokens.size.setIconBox * 4

    visible: root.files[root.kind] !== undefined
    source: visible
              ? "file://" + Quickshell.shellDir
                + "/../assets/settings-icons/" + root.files[root.kind] + ".png"
              : ""
}
