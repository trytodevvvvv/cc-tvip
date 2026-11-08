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



    property H5PopupViewModel viewModel: H5PopupViewModel{}

    property alias sourceUrl: webItem.sourceUrl

    property var webviewMargin: 0

    property var webviewColor: "#FFFFFF"

   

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

    WebViewItem {

        id: webItem

        function onRealClosed() {

            webItem.realClosed();

        }



        anchors.fill: parent

        anchors.leftMargin: webviewMargin

        anchors.rightMargin: webviewMargin

        anchors.bottomMargin: webviewMargin

        anchors.topMargin: titleBar.height

        bkColor: webviewColor

        sourceUrl: ""



        Component.onCompleted: {

            if (viewModel) {

                viewModel.setWebViewItem(webItem);

            }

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


