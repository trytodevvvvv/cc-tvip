%import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FeedFlow

import FunctionPanel



import VECreator

import PopupWndMgr

import GeneralBiz

import VipBiz



PanelSettingCommonView {

    id: root

    

    anchors.fill: parent

    

    UseGuideNew {

        id: animation_guide

        transientParent: root.Window.window

        bubbleType: PopupWinMgrDefine.UserBubbleVideoAnimationTrial

        scene: PopupWinMgrDefine.kEditorScene

        needWindow: true

        text: root.viewModel.tooltipsText

        btnText: i18n.tr("got_it_pc")

        direction: "down"

        visible: guideLoaderActive

        hasVideo: false

        deltaXOffset: width*0.5 - 12

        objHOffset: 0

        objHCenter: false

        width: 176+12

        autoplay: false

        z: 320

        guideLoaderActive: root.visible && root.viewModel.tooltipsText.length > 0

        guideLoaderVisible: guideLoaderActive

        property TrackingReportHelper trackingReportHelper: TrackingReportHelper{}

        property double startTime: 0

        onNotifyViewed:{

            var timeInterval = new Date().getTime() - startTime;

            trackingReportHelper.invokeReport("tooltip_details",

            JSON.stringify({

                action: "click",

                scene: "video_animation_stock",

                tip_script: root.viewModel.tooltipsText,

                remain_time: timeInterval

            }));

        }



        function closeWindow() {

            if (animation_guide.guideLoaderActive) {

                animation_guide.closeUseGuidePanel()

            }

        }



        function moveWindow() {

            if (animation_guide.visible) {

                animation_guide.showWindow()

            }

        }



        function showWindow() {

            for (var i = 0; i < tabControl.count; i++) {

                var item = tabControl.itemAtIndex(i);

                if (item && item.vipIdentifier == vip.video_animation_stock) {

                    var globalPos = item.mapToGlobal(0, 0);

                    animation_guide.showUseGuidePanel(globalPos.x - (width - item.width) * 0.5, globalPos.y + item.height);

                    break;

                }

            }

            if (startTime === 0) {

                startTime = new Date().getTime();

                trackingReportHelper.invokeReport( "tooltip_details",

                JSON.stringify({

                    action: "show",

                    scene: "video_animation_stock",

                    tip_script: root.viewModel.tooltipsText

                }));

            }

        }

        Connections {

             target: root.Window.window



             onXChanged: {

                 animation_guide.moveWindow();

             }

             onYChanged: {

                 animation_guide.moveWindow();

             }

        }

    }



    viewModel: DraftInspectorVideoViewModel{}



    onVisibleChanged: {

        if (visible) {

            viewModel.trackingPanelShow()

        }

    }

}


