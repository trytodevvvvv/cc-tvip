import QtQuick

import QtQuick.Controls

import FusionUI



Item {

    id: root



    signal clicked()



    property string buttonText: "Button"

    property int horizontalPadding: 12

    property int minButtonWidth: 52

    property int buttonHeight: 22

    property int fontPixelSize: 11

    property int fontWeight: Font.Medium

    property color textColor: "#FFFFFF"

    property int cornerRadius: 4

    property color backgroundColor: "#4F4F4F"



    implicitWidth: Math.max(minButtonWidth, textItem.implicitWidth + horizontalPadding)

    implicitHeight: buttonHeight

    width: implicitWidth

    height: implicitHeight



    Rectangle {

        anchors.fill: parent

        radius: root.cornerRadius

        color: root.backgroundColor



        Text {

            id: textItem

            anchors.centerIn: parent

            text: root.buttonText

            color: root.textColor

            font.pixelSize: root.fontPixelSize

            font.weight: root.fontWeight

        }



        MouseArea {

            anchors.fill: parent

            cursorShape: Qt.PointingHandCursor

            onClicked: root.clicked()

        }

    }

}


