import QtQml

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



    fixedWidth: 756

    fixedHeight: 438

    showMaxBtn: false

    showCloseBtn: false

    showMinBtn : false

    title: webRoot.title === "" ? webItem.title : webRoot.title

    onAttemptClose: {

        webRoot.realClose();

    }



    WebViewItem {

        id: webItem

        anchors.fill: parent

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


