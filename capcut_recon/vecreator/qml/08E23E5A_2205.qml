import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import FunctionPanel

import Player

import VECreator

import GeneralBizUI

import PopupWndMgr



Item {

    id: root



    property FunctionAssistantExpressesbetterViewModel viewModel: FunctionAssistantExpressesbetterViewModel{}

    

    Component.onCompleted: {

        avatarItem.viewModel = viewModel.avatarViewModel

        

        viewModel.addSubViewModel(captionOptGroup.viewModel)

        viewModel.addSubViewModel(captionGroup.viewModel)

        viewModel.addSubViewModel(eyeCorrectionGroup.viewModel)

    }



    height: {

        return 26 + panelsLayout.height

    }



    visible: {

        return (captionGroup.viewModel.visible || eyeCorrectionGroup.viewModel.visible || captionOptGroup.viewModel.visible || avatarItem.viewModel.visible)

    }



    Text {

        id: betterText

        color: LVColor.Transparency_White_050

        font: LVFont.SubtitleMedium12

        text: i18n.tr("pc_recommend_express_better")

        anchors {

            left: parent.left

            right: parent.right

            top: parent.top

        }

    }



    Column {

        id: panelsLayout

        anchors {

            top: betterText.bottom

            topMargin: 8

            left: parent.left

            right: parent.right

        }

        spacing: 4



        //auto caption

        FunctionAssistantAutoCaptionPanel {

            id: captionGroup

            width: parent.width

        }



        //eye correction

        FunctionAssistantEyeCorrectionPanel {

            id: eyeCorrectionGroup

            width: parent.width

        }



        //caption opt

        FunctionAssistantCaptionOptPanel {

            id: captionOptGroup

            width: parent.width

        }



        //ai avator

        FixedFunctionAssistantItem {

            id: avatarItem

            width: parent.width

            guideGif: "qrc:/FunctionPanel/resources/function_assistant/avatar.webp"

            guideGifSettingName: "FunctionPanel/avatar.webp"

            guideText: i18n.tr("pc_recommend_avatar_hovertip")

        }

    }

}


