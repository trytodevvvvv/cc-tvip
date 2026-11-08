import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import UserAccountCancellation



import VECreator

import GeneralBizUI

LVWindow {

    id: root



    property int pageNo: 1

    property int selectionAreaHeight: 60

    property color titleColor: LVColor.Black4

    property color selectionAreaColor : LVColor.Black1

    property bool webAgreementChecked: false



    property var webModel

    // TODO: To be confirmed

    //property var viewModel: UserAccountCancellationBrowseViewModel {

    //    onCheckStateChanged: function (checked) {

    //        nextBtn.enabled = checked;

    //    }

    //}



    fixedHeight: titleBar.height + webItem.height + selectionAreaHeight

    fixedWidth: 378

    title: i18n.tr("pc_cancell_account")



    onClosing: {

        webItem.realClosed();

    }



    LVWindow.TitleBar {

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



        function onRealClosed() {

            webItem.realClosed();

        }



        Component.onCompleted: {

            webModel.setWebViewItem(webItem);

            root.closing.connect(onRealClosed);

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



    Rectangle{

        id: selectionArea

        anchors.left: parent.left

        anchors.top: webItem.bottom

        width: parent.width

        height: selectionAreaHeight

        visible: selectionAreaHeight == 0 ? false : true

        color: selectionAreaColor



        Rectangle{

            anchors.left: parent.left

            anchors.top: parent.top

            width: parent.width

            height: 1

            color: LVColor.Line_Level2

        }



        LVButton {

            id: deleteBtn

            anchors.left: parent.left

            anchors.top: parent.top

            anchors.leftMargin: 32

            anchors.topMargin: 17

            shapeRaduis: 4

            width: 308

            height: 28

            text: i18n.tr("still_delete")



            onClicked: {

                webModel.contantAgreement()

            }

        }

    }



    QtObject {

        id: internal

        readonly property string page1Url: appContext.accountCancelGuide_1

        readonly property string page2Url: appContext.accountCancelGuide_2

    }

}






