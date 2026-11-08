import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import UserAccountCancellation

import VECreator

import GeneralBizUI



LVModalDialog {

    id: root



    property int pageNo: 1

    property var viewModel: UserAccountCancellationBrowseViewModel {

        onCheckStateChanged: function (checked) {

            nextBtn.enabled = checked;

        }

    }



    fixedHeight: titleBar.height + webItem.height + footer.height

    fixedWidth: 378

    title: i18n.tr("pc_cancell_account")



    onClosing: {

        webItem.realClosed();

    }



    LVModalDialog.TitleBar {

        id: titleBar

    }

    WebViewItem {

        id: webItem

        anchors.top: titleBar.bottom

        height: 390

        sourceUrl: pageNo === 1 ? internal.page1Url : internal.page2Url

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.leftMargin: 1

        anchors.rightMargin: 1



        Component.onCompleted: {

            root.viewModel.setup(webItem);

        }



        onLoadingStateChanged: {

            // You have to change the height here or the scroll bar will flash

            if (WebViewItem.LoadEnd === webItem.loadingState) {

                height = pageNo === 1 ? 390 : 310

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

    }

    Item {

        id: footer

        anchors.bottom: parent.bottom

        height: 54

        width: parent.width

        RowLayout {

            anchors.centerIn: parent

            layoutDirection: LVSystemInfo.isWin ? Qt.LeftToRight : Qt.RightToLeft

            spacing: 8

            visible: root.pageNo === 1



            LVButton {

                id: nextBtn

                enabled: false

                primary: true

                text: i18n.tr("pc_next_step")



                onClicked: {

                    root.viewModel.burriedAction(false);

                    pageNo = 2;

                }

            }

            LVButton {

                text: i18n.tr("cancel")



                onClicked: {

                    root.viewModel.burriedAction(true);

                    root.close();

                }

            }

        }

        LVButton {

            anchors.centerIn: parent

            text: i18n.tr("web_i_know")

            visible: root.pageNo === 2

            primary: true



            onClicked: {

                root.close();

            }

        }

    }

    QtObject {

        id: internal

        readonly property string page1Url: appContext.accountCancelGuide_1

        readonly property string page2Url: appContext.accountCancelGuide_2

    }

}


