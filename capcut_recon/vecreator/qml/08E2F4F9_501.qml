import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FeedFlow

import FunctionPanel



import VECreator

PanelSettingCommonView {

    id: root

    

    anchors.fill: parent

    

    viewModel: DraftInspectorAudioViewModel{}



    onParentChanged: {

        if (viewModel) {

            viewModel.setTabShowET()

        }

    }



    onVisibleChanged: {

        if (viewModel && visible) {

            viewModel.setTabShowET()

        }

    }

}


