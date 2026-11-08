import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import FusionUI

import HomeScene

import VECreator

import MaterialPanel

import AiTranslate

import GeneralBiz

import VipBiz



LVWindow{

    id: root

    minimumHeight:648

    minimumWidth: 1080



    Component.onCompleted: {

        vip.trackVipFunctionDetails(vip.vip_feature_ai_translate, "show")

    }



    onClosing: {

        viewModel.onPageAction("close")

    }



    onMinimumHeightChanged: {

        if (root.visibility === Window.FullScreen || root.visibility === Window.Maximized) {

            return;

        }



     //   if (height < minimumHeight) {

            height = minimumHeight

     //   }

    }

    onMinimumWidthChanged: {

        // Full screen switch Page does not change the current width and height

        if (root.visibility === Window.FullScreen || root.visibility === Window.Maximized) {

            return;

        }



      //  if (width < minimumWidth) {

            width = minimumWidth

     //   }

    }



    title: i18n.tr("pc_translate_video_audio")

    color: LVColor.Black0

    LVWindow.TitleBar {

        id: titleBar

        height: 32

        color: LVColor.Black0

        hideTitleText: true

        Item{

            id: titleInfo

            anchors.centerIn: parent

            width: titleText.contentWidth

            height: titleBar.height

            Text {

                id: titleText



                color: LVColor.Text_Primary

                font: LVFont.TextMedium12

                text: root.title

                textFormat: Text.PlainText

                anchors.verticalCenter: parent.verticalCenter

                anchors.left: titleInfo.left

            }

        }



        Image {

            id: logo

            visible: LVSystemInfo.isWin

            width: CAPCUT ? 57 : 41

            height: CAPCUT ? 32 : 10

            source: CAPCUT ? "qrc:/GeneralBizUI/resources/windows/Notification/small_logo.svg" : "qrc:/GeneralBizUI/resources/windows/Notification/logo.svg"

            sourceSize: Qt.size(width,height)

            anchors.left:parent.left

            anchors.leftMargin:12

            anchors.verticalCenter: parent.verticalCenter

        }

    }

    property AiTranslateViewModel viewModel: AiTranslateViewModel{}



    resizable: true

    deleteOnClose: true

    closeOnCtrlW: false

    showMaxBtn: true

    interceptClose: true

    onAttemptClose:{

        viewModel.attemptClose()

        root.realClose()

    }



    Timer{

        running: false

        repeat: true

        interval: 500

        onTriggered: {

            viewModel.pageID = (viewModel.pageID + 1) % 4

        }

    }

    Rectangle{

        id: container

        anchors.top: titleBar.bottom

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        color: LVColor.Clear



        Image{

            id: backgroundImage

            anchors.left: parent.left

            anchors.right: parent.right

            anchors.bottom: parent.bottom

            anchors.top: parent.top

            anchors.leftMargin: 8

            anchors.rightMargin: 8

            anchors.bottomMargin: 8

            sourceSize: Qt.size(1065, 608)

            source: "qrc:/AiTranslate/resources/ai_translate_bg.jpg";



            AiTranslateImportVideoPage {

                id: importVideoPage

                visible: viewModel.pageID === pageID

            }

            AiTranslateProgressingPage{

                id: progressingPage

                visible: viewModel.pageID === pageID

            }

            AiTranslateEditPage{

                id: editPage

                visible: viewModel.pageID === pageID

            }

        }

    }



    onVisibleChanged: {

        if (visible && editPage.visible) {

            viewModel.setupEditPage()

        }

    }

}


