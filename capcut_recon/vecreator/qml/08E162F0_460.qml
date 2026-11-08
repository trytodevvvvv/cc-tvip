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



    property var viewModel: DraftInspectorTextTrackingViewModel{}

    

    property bool isTextTemplate: false



    TrackerSettingsBaseView {

        id: textTrackingSettingView



        anchors.fill: parent

    }

}


