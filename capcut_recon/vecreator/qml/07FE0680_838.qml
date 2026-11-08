import QtQuick

Item {
    id: root
    property var indicatorWindow: null
    anchors.fill: parent
    clip: true

    Rectangle {
        anchors.fill: parent
        color: "transparent"
    }

    Rectangle {
        x: indicatorWindow ? indicatorWindow.indicatorX : 0
        y: indicatorWindow ? indicatorWindow.indicatorY : 0
        width: indicatorWindow ? indicatorWindow.indicatorWidth : 0
        height: indicatorWindow ? indicatorWindow.indicatorHeight : 0
        visible: indicatorWindow
                 && indicatorWindow.indicatorVisible
                 && width > 0
                 && height > 0
        color: "transparent"
        radius: 4
        border.color: indicatorWindow ? indicatorWindow.indicatorColor : "#00C1CD"
        border.width: indicatorWindow ? indicatorWindow.indicatorBorderWidth : 1
    }
}

