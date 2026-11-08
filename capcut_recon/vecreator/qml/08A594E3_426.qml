import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import FunctionPanel



import VECreator

import FeedFlow

PanelSettingCommonView {

    id: root

    

    anchors.fill: parent

    

    viewModel: TextInSubDraftViewModel{}

    

    controlBarVisible: true

    

    Component.onCompleted: {

        viewModel.onComponentCompleted()

    }



}


