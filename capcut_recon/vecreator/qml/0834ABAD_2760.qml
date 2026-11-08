import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Feedback

import FusionUI

import VECreator

import GeneralBiz

import MaterialPanel

import Feedback

import GeneralBizUI



LVWindow {

    id: feedbackInCustomWindow

    width: 400

    height: 680

    fixedHeight: (Screen.height > (720 + 40) ? 720 : 620)

    fixedWidth: CAPCUT ? 420 : 400

    interceptClose: true

    showMinBtn: false

    title: i18n.tr("im_get_support_button")

    visible: true

    flags: Qt.Window | Qt.WindowStaysOnTopHint

    property FeedbackImViewModel viewModel: FeedbackImViewModel {

        url: MessageListViewModel.smartImEntranceUrl

    }



    Connections {

        target: viewModel

        function onCloseWebWindow() {

            feedbackInCustomWindow.realClose();

        }



        function onManualTitleChanged() {

            titleBar.title = viewModel.manualTitle;

        }

    }



    readonly property bool isOSX: vePlatform.isOSX()



// When closed

    onAttemptClose: {

        feedbackInCustomWindow.realClose();

    }



    LVWindow.TitleBar {

        id: titleBar

    }



    Rectangle {

        id: control

        color: "transparent"

        anchors.top: titleBar.bottom

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.bottom: parent.bottom



        function onRealClosed() {

            webItem.realClosed()

        }



        function loadingStatus() {

            return webItem.loadingState

        }



        WebViewItem {

            id: webItem

            anchors.fill: parent

            bkColor: "#FFFFFF"

            Component.onCompleted: {

                if (viewModel) {

                    viewModel.setWebViewItem(webItem)

                    showBrowserWidget(true);

                }

            }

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



        Connections {

            target: webItem

            function onSigLoadEnd(http_status_code) {

                if (viewModel) {

                    viewModel.logHttpRetCode(http_status_code)

                }

            }

        }



        Connections {

            target: MessageListViewModel

            function onSmartImEntranceUrlChanged() {

                webItem.sourceUrl = MessageListViewModel.smartImEntranceUrl

                webItem.reload();

            }

        }

    }

}


