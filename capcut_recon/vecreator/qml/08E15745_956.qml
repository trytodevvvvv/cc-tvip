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



    property var viewModel: DraftInspectorTextLyricsViewModel{}



    property bool isTextTemplate: false

    

    Loader {

        id: massEditViewLoader

        anchors.fill: parent

        active:!viewModel.massEditViewV2Enabled()

        

        sourceComponent: MassEditView{

            baseViewModel: viewModel.handler(false)

            anchors.fill: parent

        }

    }

    

    Loader {

        id: massEditViewV2Loader

        anchors.fill: parent

        active:viewModel.massEditViewV2Enabled()

        

        sourceComponent: MassEditViewV2{

            baseViewModel: viewModel.handler(false)

            metaType: "lyrics"

            anchors.fill: parent

        }

    }

}


