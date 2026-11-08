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



    property FunctionAssistantSoundsbetterViewModel viewModel: FunctionAssistantSoundsbetterViewModel {}

    

    Component.onCompleted: {

        viewModel.addSubViewModel(enhanceVoicePanel.viewModel)

        viewModel.addSubViewModel(loudnessConsistencyItem.viewModel)

    }



    height: {

        if (!visible) {

            return

        }

        return 26 + panelsLayout.height

    }

    visible:{

        return (enhanceVoicePanel.viewModel.visible || loudnessConsistencyItem.viewModel.visible)

    }

    Text {

        id: betterText

        color: LVColor.Transparency_White_050

        font: LVFont.SubtitleMedium12

        text: i18n.tr("pc_recommend_sound_better")

        anchors {

            left: parent.left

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



        FunctionAssistantEnhanceVoicePanel {

            id: enhanceVoicePanel

        }



        FunctionAssistantLoudnessNormalizeView {

            id: loudnessConsistencyItem

        }

    }

}


