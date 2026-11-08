import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI



import account_service

import VipBiz



Item {

    id: root



    property bool selectAISoundFromDeeplink: false

    property AISoundPanelViewModel viewModel: AISoundPanelViewModel {}

    property bool valid: viewModel.hasValidSegment && !viewModel.multiSelect && !viewModel.selectOtherSegment

    property bool inited: false



    AISoundEmptyPage{

        y: (root.height - height - (root.valid ? 73 : 0)) / 2

        visible: !content.visible

        text: {

            if(viewModel.multiSelect){

                return i18n.tr("pc_int_sound_effect_mutichoose_remind")

            }

            if(!viewModel.hasValidSegment){

                return i18n.tr("pc_int_sound_effect_video_remind")

            }

            return i18n.tr("pc_int_sound_effect_intro_title")

        }

    }



    AISoundHistoryPage{

        id: content

        visible: root.valid && content.count > 0

        anchors.top: parent.top

        anchors.bottom: creditBar.top

        anchors.left: parent.left

        anchors.right: parent.right



        anchors.topMargin: 20

        anchors.leftMargin: 12

    }



    // Points bar

    AISoundCreditBar {

        id: creditBar

        anchors.bottom: bottomBar.top

        visible: root.valid && !vip.isLimitFree(vip.ai_sound)

        height: visible ? 37 : 0

        width: parent.width

        amount: viewModel.amount

    }

    AISoundBottomBar{

        id: bottomBar

        height: 36

        visible: root.valid

        count: content.count //> 0 ? i18n.tr("pc_int_sound_effect_regenerate") : i18n.tr("pc_int_sound_effect_intro_button")

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        amount: viewModel.amount

    }

    MouseArea{

        anchors.fill: parent

        propagateComposedEvents: true

        

        onPressed:  {

            var globalPos = root.mapToGlobal(mouse.x, mouse.y)

            content.checkEndPreview(globalPos)

            mouse.accepted = false

        }

        onReleased: mouse.accepted = true

    }

    Component.onCompleted: {

        viewModel.setContentItem(root)

        root.inited = true

    }



    onVisibleChanged: {

        if(visible){

            viewModel.updateSegmentData()

            viewModel.reportShowAISound(root.selectAISoundFromDeeplink)

            viewModel.reportActionAISound("show")

        }else {

            if(root.inited)

                viewModel.reportActionAISound("click_close_without_apply_audio_effect")

        }

    }

}


