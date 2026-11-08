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



    property var viewModel: DraftInspectorVideoDigitalHumanStyleViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(presenterSettingView.aiAvatarSettingViewModel)

        viewModel.addSubViewModel(presenterSettingView.aiAvatarMaskSettingViewModel)

        viewModel.addSubViewModel(presenterSettingView.mouthShapeViewModel)

    }



    useInternalFlickable: true



    embeddedControlBarView: presenterSettingView.controlBarContainer



    PresenterSettingSubView {

        id: presenterSettingView



        anchors.fill: parent

    }

    

    Connections {

        target: viewModel

        

        onUpdated: {

            presenterSettingView.updateList()

        }

    }

}


