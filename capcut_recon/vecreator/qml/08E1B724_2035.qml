import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import QtQuick.Window

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import FunctionPanel



import VECreator

LVInfoDialog {

    id: root



    property bool confirmedClose: false

    property CopyMaterialViewModel copyMaterialViewModel: viewModel

    property var viewModel: null



    deleteOnClose: false

    fixedHeight: 139

    fixedWidth: 400

    subTextWidth: 400 - 32

    mainText: viewModel.mainText



    onClosing: {

        if (!confirmedClose) {

            copyMaterialViewModel.cancelCopy();

        }

        viewModel.close();

        confirmedClose = false;

    }



    ProgressBar {

        id: progress

        anchors.left: parent.left

        anchors.leftMargin: 16

        anchors.right: parent.right

        anchors.rightMargin: 16

        anchors.top: parent.top

        anchors.topMargin: 80

        height: 2



        background: Rectangle {

            anchors.fill: progress

            color: LVColor.Black5

            radius: 1

        }

        contentItem: Rectangle {

            anchors.left: progress.left

            anchors.verticalCenter: progress.verticalCenter

            color: LVColor.Brand_Primary_Default

            height: progress.height

            radius: 1

            width: progress.visualPosition * progress.width

        }

    }

    LVButton {

        id: cancel

        anchors.bottom: parent.bottom

        anchors.bottomMargin: 16

        anchors.right: parent.right

        anchors.rightMargin: 16

        height: 24

        text: i18n.tr("cancel")



        onClicked: {

            confirmedClose = true;

            copyMaterialViewModel.cancelCopy();

        }

    }

    Connections {

        function onProgress(progress_value, progress_text) {

            progress.value = progress_value;

            root.subText = progress_text;

        }



        target: viewModel

    }

}


