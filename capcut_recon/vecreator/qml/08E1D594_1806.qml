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



    property FunctionAssistantLookbetterViewModel viewModel: FunctionAssistantLookbetterViewModel {}

    

    Component.onCompleted: {

        viewModel.addSubViewModel(autoAdjustPanel.viewModel)

        viewModel.addSubViewModel(colorCorrectPanel.viewModel)

        viewModel.addSubViewModel(enhanceQualityPanel.viewModel)

        viewModel.addSubViewModel(retouchPanel.viewModel)

    }

    height: {

        if (!visible) {

            return

        }

        return 26 + panelsLayout.height

    }

    visible:{

        return (autoAdjustPanel.viewModel.visible || colorCorrectPanel.viewModel.visible  || enhanceQualityPanel.viewModel.visible || retouchPanel.viewModel.visible)

    }

    Text {

        id: betterText

        color: LVColor.Transparency_White_050

        font: LVFont.SubtitleMedium12

        text: i18n.tr("pc_recommend_look_better")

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



        FunctionAssistantAutoAdjustPanel {    

            id: autoAdjustPanel

        }



        FunctionAssistantColorCorrectionPanel {    

            id: colorCorrectPanel

        }



        FunctionAssistantEnhanceQualityPanel {    

            id: enhanceQualityPanel

        }



        FunctionAssistantRetouchPanel {

            id: retouchPanel

        }

    }

}


