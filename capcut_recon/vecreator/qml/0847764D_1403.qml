import QtQuick

import VECreator

import Player

import GeneralBiz

import FusionUI



RectangleSelectorBase {

    id: root

    viewModel: CustomTrackingAreaSelectViewModel {}

    property bool showGuide: viewModel.showGuide

    onEndSizeUpdate: {

        viewModel.updateSelectAreaGeometry()

    }



    onEndMoveUpdate: {

        viewModel.updateSelectAreaGeometry()

    }



     LVSVGImage {

        id: arrowImage

        rotation: 320

        source: "qrc:/GeneralBiz/resources/oobe/short_arrow.svg"

        visible: showGuide

        width: 50

        height: 30

        anchors {

            bottom: root.top

            bottomMargin: 14

            left: root.left

            leftMargin: root.width / 4

        }

    }



    Text {

        color: LVColor.White0_Text_Primary

        font: LVFont.SubtitleSemibold13

        height: 34

        visible: showGuide

        text: i18n.tr("mob_shot_tracking_move_zone")

        verticalAlignment: Text.AlignVCenter

        anchors {

            bottom: arrowImage.top

            bottomMargin: 8

            horizontalCenter: arrowImage.horizontalCenter  

        }



        onVisibleChanged: {

            if (visible) {

                guideShowTimer.restart()

                viewModel.enterShowGuide()

            } 

        }

    }



    Timer {

        id: guideShowTimer

        interval: 3000 // 
