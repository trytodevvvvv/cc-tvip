import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import Qt5Compat.GraphicalEffects

import GeneralBiz

import GeneralBizUI



import FusionUI

import VECreator

Popup {

    id: root



    property color bgColor: LVColor.Black6_Btn_Level3

    property string contentText: "bubble popup default text"

    property real sideMargin: 8

    property real sideRadius: 8

    property real textHeight: 16



    width: textRect.width + sideMargin * 2

    height: textRect.height + sideMargin * 2

    // modal: true

    // focus: true

    // closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

    // color: LVColor.Clear



    background: Rectangle {

        color: LVColor.Clear

    }



    // triangle

    Rectangle {

        id: triangleShape

        property real stepLength: root.sideMargin // / Math.cos(Math.PI / 4)



        y: textRect.y + textRect.height - height / 2

        anchors.horizontalCenter: parent.horizontalCenter

        width: stepLength

        height: stepLength

        color: bgColor

        rotation: 135

    }



    // The body frame of the bubble

    Rectangle {

        id: textRect



        // anchors.fill: parent

        anchors.horizontalCenter: referenceRect.horizontalCenter

        anchors.margins: sideMargin

        anchors.centerIn: parent

        width: mainText.contentWidth + sideMargin * 2

        height: mainText.contentHeight + sideMargin * 2

        color: bgColor

        radius: sideRadius



        Text {

            id: mainText

            text: root.contentText

            anchors.centerIn: parent



            color: LVColor.White0_Text_Primary

            font: LVFont.ButtonRegular11

            lineHeight: root.textHeight

            lineHeightMode: Text.FixedHeight

            wrapMode: Text.NoWrap // Text.WordWrap



            horizontalAlignment: Text.AlignHCenter

            verticalAlignment: Text.AlignVCenter

        }

    }



    // The triangle points to the reference

    // Shape {

    //     property real stepLength: root.sideMargin

    //     width: stepLength * 2

    //     height: stepLength

    //     // border.width: 1

    //     // border.color: "black"



    //     anchors.horizontalCenter: parent.horizontalCenter

    //     anchors.top: textRect.bottom

    //     // anchors.bottom: parent.bottom



    //     ShapePath {

    //         fillColor: "red" // root.bgColor

    //         strokeColor: "red" // LVColor.Clear

    //         strokeWidth: 4

    //         startX: 0; startY: 0

    //         PathLine { x: stepLength; y: stepLength }

    //         PathLine { x: stepLength * 2; y: 0 }

    //         PathLine { x: 0; y: 0 }

    //     }

    // }

}
