import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FunctionPanel



import VECreator

import Purchase

import FusionUI



PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorProjectConfigAIGenerateViewModel {}



    Component.onCompleted: {

        viewModel.addSubViewModel(aiGenerateView.viewModel)

    }



    embeddedControlBarView: {

        if (!aiGenerateView.controlBarVisible) {

            return null

        }

        return aiGenerateView.controlBarContainer

    }



    AIGenerateHistoryView {

        id: aiGenerateView

        anchors.fill: parent

    }

}


