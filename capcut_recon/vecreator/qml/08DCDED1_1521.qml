import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

import FunctionPanel

Item {

    id: root



    property alias textColor: titleText.color

    property alias textFont: titleText.font

    property alias textContent: titleText.text

    property alias textImplicitWidth: titleText.implicitWidth

    property alias tipContent: iconTip.text



    Text {

        id: titleText



        anchors {

            verticalCenter: parent.verticalCenter

            left: parent.left

        }

        width: Math.min(root.width - 4 - tipIcon.width, titleText.implicitWidth)

        maximumLineCount: 1

        text: ""

        color: LVColor.Text_Primary

        font: LVFont.ButtonRegular11

        elide: Text.ElideRight

        verticalAlignment: Text.AlignVCenter



        LVToolTip {

            anchors.fill: parent

            visible: parent.truncated && parent.visible

            text: parent.text

        }

    }



    Item {

        height: 10

        width: 10



        anchors {

            verticalCenter: parent.verticalCenter

            left: titleText.right

            leftMargin: 4

        }



        Image {

            id: tipIcon

            anchors.fill: parent

            cache: true

            source: "qrc:/Export/resources/sharetip.svg"

            sourceSize: Qt.size(10, 10)

        }

        LVToolTip {

            id: iconTip

            anchors.fill: parent

            text: ""

        }

    }

}


