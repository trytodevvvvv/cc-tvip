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



    // [cjh todo] The existing implementation of motion tracking does not seem to require ViewModel binding, so it will not be processed first

    //property var viewModel: DraftInspectorVideoSpeedViewModel{}



    useInternalFlickable: true



    embeddedControlBarView: {

        if (!visible || !trackSettingView.isShowControlBar) {

            return null

        }

        

        return trackSettingView.controlBarContainer

    }



    TrackerSettingsBaseView {

        id: trackSettingView



        anchors.fill: parent



        isCustomControlBar: false

        // enabledEntrance: !root.viewModel.isContainAiAvadar [cjh todo] How to bind this property of the global

    }

}


