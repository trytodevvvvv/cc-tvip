 2024 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick

import QtQuick.Controls

import FusionUI

import GeneralBizUI



LVModalDialog {

    property LicenseDialogViewModel viewModel



    fixedWidth: 480

    fixedHeight: 500

    resizable: false

    showMinBtn: false

    showCloseBtn: true

    color: LVColor.Black0

    closeOnCtrlW: false

    title: viewModel.title



    onClosing: {

        viewModel.close();

    }



    LVWindow.TitleBar {

        id: titleBar

    }



    Item {

        anchors.fill: parent

        anchors.topMargin: titleBar.height

        

        // Terms Page

        LicensePage {

            anchors.centerIn: parent

            pageViewModel: viewModel.pageViewModel

        }

    }

}


