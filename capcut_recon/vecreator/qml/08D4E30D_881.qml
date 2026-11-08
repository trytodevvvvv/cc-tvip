pimport QtQml.Models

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



    property var viewModel: DraftInspectorVideoAdjustViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(adjustSettingView.baseViewModel)

    }

    

    embeddedControlBarView: {

        if (!adjustSettingView.controlBarVisible) {

            return null

        }

        return adjustSettingView.controlBarContainer

    }



    AdjustSettingSubView {

        id: adjustSettingView



        anchors.fill: parent

    }



    Connections {

        target: viewModel

        function onUpdated() {

            adjustSettingView.hdrSettingVisible = viewModel.isDifferentColorSpace()

        }

    }

}


