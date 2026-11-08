import QtQuick

import Qt5Compat.GraphicalEffects

import FusionUI

import VipBiz



Rectangle {

    color: "#0AEBCBAA"

    radius: 8

    height: descText.y + descText.height + 9

    id: root

    property string title: ""

    property string describetion: ""

    VipText {

        id: gradientText

        font: LVFont.ButtonSemibold11

        text: root.title

        anchors {

            left: parent.left

            top: parent.top

            leftMargin: 12

            topMargin: 11

        }

    }

    Text {

        text: root.describetion

        font: LVFont.ButtonRegular11

        color: LVColor.Grey2

        anchors.left: parent.left

        anchors.top: gradientText.bottom

        anchors.leftMargin: 12

        anchors.topMargin: 4

        anchors.right: parent.right

        anchors.rightMargin: 14

        wrapMode: Text.WordWrap

        id: descText

    }

}


