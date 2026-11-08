import QtQuick

import GeneralBizUI

import FusionUI



LVWindow {

    id: root

    property var viewModel



    width: 500

    height: 300

    movable: true

    resizable: false

    showMinBtn: false

    showMaxBtn: false

    showCloseBtn: true

    enableFixMacBackgroundColor: true

    interceptClose: true

    modality: Qt.ApplicationModal



    onAttemptClose: {

        viewModel.close()

    }



    Rectangle {

        anchors.fill: parent

        color: LVColor.Fill_Background_Level3

        radius: 8

    }

    

    QUIButton {

        width: 120

        height: 32

        anchors.centerIn: parent

        title: "Mock Import"

        onClicked: {

            viewModel.confirmMock()

        }

    }

}
