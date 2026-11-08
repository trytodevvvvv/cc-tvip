import QtQml

import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import GeneralBizUI



QUIShapeRectangle {

    id: root

    property alias title: loginTitle.text

    property alias logo: loginLogo.source



    radius: 8

    color: mouseArea.containsMouse ? hoverColor : normalColor

    property color normalColor: LVColor.Clear

    property color  hoverColor: LVColor.Fill_Button_Level2

    borderColor: LVColor.Line_Level3

    borderWidth: 1



    signal clicked()

    

    Image {

        id: loginLogo

        width: 24

        height: 24

        source: ""

        anchors.left: parent.left

        anchors.leftMargin: 16

        anchors.verticalCenter: parent.verticalCenter

    }

    

    Text {

        id: loginTitle

        anchors.centerIn: parent

        text: ""

        font: LVFont.TextMedium12

        color: LVColor.White00

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true

        acceptedButtons: Qt.LeftButton

        cursorShape: Qt.PointingHandCursor



        onClicked: {

            root.clicked()

        }

    }

}


