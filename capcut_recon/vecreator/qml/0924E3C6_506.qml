import QtQuick

import QtQuick.Layouts

import Cover

import FusionUI



import VECreator

Item {

    id: root

    anchors.fill: parent

    property MaterialContentControlViewModel viewModel: null



    Item {

        id: contentRoot

        anchors.fill: parent

        property real leftPanelWidth: viewModel ? viewModel.leftPanelWidth : 86

    }

    Component.onCompleted: {

        console.log("MaterialContentControl.qml completed")

        viewModel.setContentRoot(contentRoot)

    }

}


