import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FunctionPanel



import VECreator

import Purchase

import FusionUI

import DigitalHuman

PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorTextDigitalHumanViewModel{}

    

    property bool isTextTemplate: false



    property AiAvatarViewContext aiAvatarViewContext: AiAvatarViewContext{

        avatarPanelFold: true

        viewEntranceType: AiAvatarViewContext.ViewEntranceType.TextEntrance

    }



    property AiAvatarSettingViewModel aiAvatarSettingViewModel: AiAvatarSettingViewModel {

        viewContext: root.aiAvatarViewContext

    }



    Loader {

        anchors.fill: parent

        active: true

        sourceComponent: AiAvatarPanel {

            aiAvatarSettingViewModel: root.aiAvatarSettingViewModel

        }

    }

    

    Component.onCompleted: {

        viewModel.updateHandler(aiAvatarSettingViewModel)

    }

}


