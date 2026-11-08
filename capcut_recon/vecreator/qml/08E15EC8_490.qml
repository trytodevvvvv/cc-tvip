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



    property DraftInspectorTextHighlightViewModel viewModel: DraftInspectorTextHighlightViewModel{}



    property bool isTextTemplate: false



    HighlightEdit {

        anchors.fill: parent

        baseViewModel: viewModel.handler(false)

    }

}


