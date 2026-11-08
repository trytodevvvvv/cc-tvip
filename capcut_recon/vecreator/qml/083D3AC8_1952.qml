 2024 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick

import GeneralBiz

import GeneralBizUI

import FusionUI

import MaterialPanel

import VECreator

import FunctionPanel

import QtQuick.Controls



LVModalDialog {

    id: root



    property AudioRecordViewModel viewModel

//    property int pageID: viewModel.pageID

    width: 480

    height: 500

    resizable: false

    showMinBtn: false

    showCloseBtn: true

    title: i18n.tr("pc_translate_statement")

    color: LVColor.Black0

    deleteOnClose: true

    interceptClose: true

    closeOnCtrlW: false



    // When closed, a secondary confirmation is required

    onAttemptClose: {

        if (viewModel.needClose()) {

            root.realClose()

        }

    }

    onClosing: {

//        if (viewModel.pageID === 0) {

//            AITranslateReportManager.reportLegalConfirm("close");

//        } else if (viewModel.pageID === 1) {

//            AITranslateReportManager.reportVoiceConfirmRecordPage("close", "", -1, "");

//        }

        viewModel.onClosing()

    }

//    onPageIDChanged: {

//        if (pageID == 1) {

//            licenseView.visible = false

//            recordContainter.visible = true

//            width = 480

//            height = 500

//            title = i18n.tr("pc_translate_video_audio")

//            viewModel.switchToRecordView();

//        }

//    }

    Connections {

        target: viewModel

        function onClose() {

//            root.realClose()

        }

    }



    LVWindow.TitleBar {

        id: titleBar

    }





    Item {

        id: contentItem

        anchors.fill: parent

        anchors.topMargin: titleBar.height



        // Recording page

        AudioRecordPanel {

            id: recordContainter

            viewModel: root.viewModel

            anchors.fill: parent

        }

    }

}




