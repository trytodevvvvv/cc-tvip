import QtQuick

import GeneralBiz

import FusionUI

import TimeLine

import Player



import VECreator

import TextEditor

import PopupWndMgr

import FunctionPanel

import GeneralBizUI

UseGuideNew {

    id: root

    property MainTimeLineCanvasViewModel viewModel: null



    bubbleType: PopupWinMgrDefine.UserBubbleDoubleClickSegmentEdit

    scene: PopupWinMgrDefine.kEditorScene

    needWindow: true

    text: root.viewModel.subDraftGuideTips

    btnText: root.viewModel.subDraftGuideBtnTips

    direction: root.viewModel.subDraftGuideDirection

    visible: true

    width: (CAPCUT)? 176 + 12 + 28 : 176 + 12 + 9

    autoplay: false

    z: 320

    

    property bool isHasNextStep : false

    guideLoaderVisible: guideLoaderActive



    content: AnimatedImage {

        id: player_image

        width: 160

        height: root.hasVideo ? 114 : 0

        antialiasing: true

        asynchronous: true

        fillMode: Image.PreserveAspectCrop

        playing: visible

        smooth: true

        source : root.viewModel.subDraftGuideSource

        visible: false



        onStatusChanged: {

            if (player_image.status == AnimatedImage.Ready) {

                player_image.visible = true;

            }

        }



        MouseArea {

            anchors.fill: parent



            onClicked: {

                mouse.accept = true;

                root.viewModel.subDraftGuideToMaterial(root.isHasNextStep)

                root.closeUseGuidePanel()

            }

            onPressAndHold: mouse.accept = true

            onPressed: mouse.accept = true

            onReleased: mouse.accept = true

        }

    }



    onNotifyViewed:{

        root.viewModel.subDraftGuideToMaterial(root.isHasNextStep)

        root.closeUseGuidePanel()

    }



    onCloseBtnClicked:{

        root.viewModel.subDraftGuideToMaterial(root.isHasNextStep)

        root.closeUseGuidePanel()

    }



    function closeWindow() {

        if (root.visible) {

            root.closeUseGuidePanel()

        }

    }

    

    function moveWindow() {

        if (root.visible) {

            root.showWindow()

        }

    }

}


