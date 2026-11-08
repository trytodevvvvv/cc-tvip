import QtQuick

import QtQuick.Layouts

import FusionUI



import VECreator

import GeneralBiz

Rectangle {

    id : root

    color: LVColor.White0A

    radius: 8

    property alias title: titleView.text

    property alias describe: descView.text

    property alias buttonName: buttonView.text

    signal clickedButton()

    Text {

        id: titleView

        color: LVColor.White0_Text_Primary

        font: LVFont.H6Headline14

        anchors {

            left: parent.left

            leftMargin:20

            top:parent.top

            topMargin:20

            right:parent.right

        }

        height: 22

    }



    Text {

        id: descView

        color: LVColor.Grey4

        font: LVFont.OverlineRegular10

        lineHeight: 0.8 

        anchors {

            left: parent.left

            leftMargin:20

            top:titleView.bottom

            topMargin:4

            right:parent.right

            rightMargin:20

        }

        wrapMode:Text.WordWrap

    }



    LVButton {

        id: buttonView

        width: 72

        height: 24

        hoveredBackgroundColor: LVColor.White1A

        onClicked: {

            root.clickedButton()

        }

        anchors {

            left: parent.left

            leftMargin:20

            top:descView.bottom

            topMargin: CAPCUT ? 16: (descView.contentHeight > 14 ? 10 :16)

        }

    }









}
