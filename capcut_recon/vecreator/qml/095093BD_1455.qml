import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview



Item{

    id: root

    height: titleText.height + (introduce.visible ? (introduce.anchors.topMargin + introduce.height) : 0)

    

    property alias introduceVisible: introduce.visible

    property alias introduceHeight: introduce.height

    

    function isShowIntroduce(show) {

        introduce.isShowItem(show)

    }

    

    Text{

        id: titleText

        anchors.left: parent.left

        width: implicitWidth

        font: LVFont.H5Headline16

        color: LVColor.Text_Primary

        text: i18n.tr("brand_kit")

    }



    LVSVGImage {

        id: helpBtn

        anchors.left: titleText.right

        anchors.leftMargin: 4

        anchors.verticalCenter: titleText.verticalCenter

        width: 10

        height: 10

        sourceSize: Qt.size(width * 2, height * 2)

        source: "qrc:/GeneralBizUI/resources/others/helptip.svg"

        MouseArea {

            anchors.fill: parent

            cursorShape: Qt.PointingHandCursor

            onClicked: {

                root.isShowIntroduce(!introduce.visible)

            }

        }

    }

    

    BrandKitIntroduceCom{

        id: introduce

        visible: !LVSystemInfo.isMobile

        anchors {

            top: titleText.bottom

            topMargin: 16

        }

    }

}


