import QtQuick

import FusionUI

import MaterialPanel



import VECreator

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBizUI





Rectangle {

    id: root

    height: 24

    radius: 12

    color: selected ? LVColor.White1A : LVColor.Alpha4W

    property bool selected: false

    property alias titleText: title.text

    property alias iconSource: imageIcon.source

    signal clicked()

    Text {

        id: title

        visible: text.length > 0

        anchors.centerIn: parent

        color: selected ? LVColor.Text_Primary : LVColor.Grey4

        font: LVFont.ButtonSemibold11

        height:16

        horizontalAlignment: Text.AlignHCenter

    }

    Image {

        visible: text.length == 0

        id: imageIcon

        anchors.centerIn: parent

        width: 24

        height: 24

    }

    MouseArea {

        anchors.fill: parent

        onClicked: {

            if(!parent.selected) {

                root.clicked()

            }

        }

    }

}


