aimport QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI

LVModalDialog {

    id: webRoot



    property alias sourceUrl: webItem.sourceUrl

    property var webModel

    deleteOnClose: true

    property string titleInfo: webModel.titleInfo

    fixedWidth: 356

    fixedHeight: 361

    showMaxBtn: false

    showCloseBtn: true

    showMinBtn : false

    onAttemptClose: {

        webRoot.realClose();

    }



    onClosing: {

        webModel?.close()

    }

    LVModalDialog.TitleBar {

        id: titleBar

        height: 36

        Text {

            id: info

            anchors.horizontalCenter: parent.horizontalCenter

            text: webRoot.titleInfo

            color: LVColor.Text_Primary

            font: LVFont.ButtonSemibold11

            height: parent.height

            verticalAlignment: Text.AlignVCenter

        }

    }

    WebViewItem {

        id: webItem

        anchors.fill: parent

        anchors.topMargin: titleBar.height

        bkColor: LVColor.Black1

        sourceUrl: ""

        function onRealClosed() {

            webItem.realClosed();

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

        Component.onCompleted: {

            if (webModel) {

                webModel.setWebViewItem(webItem);

            }

            webRoot.closing.connect(onRealClosed);

        }

    }

}


