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

    id: feedbackHelperWindow

    width: 370

    height: 680

    fixedHeight: Screen.height > (720 + 40) ? 720 : 620

    fixedWidth: CAPCUT ? 420 : 375

    interceptClose: true

    showMinBtn: false

    title: i18n.tr("help_center")

    flags: Qt.Window | Qt.WindowStaysOnTopHint

    property FeedbackImViewModel viewModel: FeedbackImViewModel {

        url: MessageListViewModel.imHelperUrl

    }



    Connections {

        target: viewModel

        function onCloseWebWindow() {

            feedbackHelperWindow.realClose();

        }



        function onManualTitleChanged() {

            titleBar.title = viewModel.manualTitle;

        }

    }



    readonly property bool isOSX: vePlatform.isOSX()



// When closed

    onAttemptClose: {

        feedbackHelperWindow.realClose();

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

            // sourceUrl: MessageListViewModel.imHelperUrl // Cannot be bound with attributes, it will be invalid, the reason is unknown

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

            function onImHelperUrlChanged() {

                webItem.sourceUrl = MessageListViewModel.imHelperUrl

                webItem.reload();

            }

        }

    }

}


