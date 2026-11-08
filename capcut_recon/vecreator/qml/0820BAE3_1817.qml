import QtQuick



Rectangle {

    id: root



    signal clicked()



    property string text: ""

    property int textPixelSize: 20

    property color textColor: enabled ? "#D8D8D8" : "#777777"

    property color backgroundColor: "transparent"

    property color hoveredColor: "#333333"

    property color pressedColor: "#424242"

    property bool hoverActive: false

    property bool suppressHoverUntilMove: false



    width: 24

    height: 24

    radius: 4

    color: !enabled ? backgroundColor

                    : (mouseArea.pressed ? pressedColor

                                         : (hoverActive ? hoveredColor : backgroundColor))

    opacity: enabled ? 1 : 0.55



    onEnabledChanged: {

        hoverActive = false

        suppressHoverUntilMove = enabled

    }



    Text {

        anchors.centerIn: parent

        text: root.text

        color: root.textColor

        font.pixelSize: root.textPixelSize

        font.weight: Font.DemiBold

        verticalAlignment: Text.AlignVCenter

        horizontalAlignment: Text.AlignHCenter

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        enabled: root.enabled

        hoverEnabled: true

        cursorShape: Qt.PointingHandCursor

        onEntered: {

            if (!root.suppressHoverUntilMove) {

                root.hoverActive = true

            }

        }

        onExited: {

            root.hoverActive = false

            root.suppressHoverUntilMove = false

        }

        onPositionChanged: {

            root.suppressHoverUntilMove = false

            root.hoverActive = containsMouse

        }

        onPressed: {

            root.suppressHoverUntilMove = false

            root.hoverActive = true

        }

        onClicked: root.clicked()

    }

}


