import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FeedFlow

import FunctionPanel



import VECreator

import "EditEx"



PanelSettingCommonView {

    id: root



    readonly property bool aiFontGenerating: viewModel ? viewModel.aiFontGenerating : false



    anchors.fill: parent



    titleBarVisible: !aiFontGenerating

    tabControl.enabled: !aiFontGenerating

    flickableContentItem.visible: !aiFontGenerating

    flickableContentItem.enabled: !aiFontGenerating



    TextAIFontSettingSubView {

        anchors.fill: parent

        z: 1

        visible: root.aiFontGenerating

    }



    viewModel: DraftInspectorTextTemplateViewModel{}

}


