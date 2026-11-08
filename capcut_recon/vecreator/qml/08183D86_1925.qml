import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI

import CustomisePopup

LVModalDialog {

    id: root



    property LynxPopupViewModel viewModel: LynxPopupViewModel{}

    property alias sourceUrl: webItem.sourceUrl

    property var webviewMargin: 0

   

    showCloseBtn: true

    deleteOnClose: false 

    enableFixMacBackgroundColor: true

    fixedHeight: viewModel.height

    fixedWidth: viewModel.width

    modality: Qt.ApplicationModal

    resizable: false

    visible: false

    title: viewModel.title === "" ? webItem.title : viewModel.title



    interceptClose: true

    onAttemptClose: {

        viewModel.closeWindow()  

    }



    Connections {

        target: viewModel



        function onSigCloseWindow() {

            root.realClose()

        }

    }



    LVWindow.TitleBar {

        id: titleBar

    }

    LynxWebViewItem {

        id: webItem

        function onRealClosed() {

            webItem.realClosed();

        }



        anchors.fill: parent

        anchors.leftMargin: webviewMargin

        anchors.rightMargin: webviewMargin

        anchors.bottomMargin: webviewMargin

        anchors.topMargin: titleBar.height

        sourceUrl: viewModel.channel()



        Component.onCompleted: {

            viewModel.setLynxItem(webItem);

            root.closing.connect(onRealClosed);

        }



        LoadTipPanel {

            id: loadingImage

            failLoadingText: i18n.tr("pc_failed_to_load")

            isLoading: WebViewItem.Loading === webItem.loadingState

            loadingText: i18n.tr("loading")

            visible: WebViewItem.LoadEnd !== webItem.loadingState



            onSignalRetry: {

                webItem.reload();

            }

        }

    }

}


