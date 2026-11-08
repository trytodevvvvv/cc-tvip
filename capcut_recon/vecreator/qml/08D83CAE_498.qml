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



    property var viewModel: DraftInspectorVideoAIGCViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(videoSettingView.viewModel)

    }



    AIGCSettingSubView {

        id: videoSettingView

        anchors.fill: parent

    }

}


