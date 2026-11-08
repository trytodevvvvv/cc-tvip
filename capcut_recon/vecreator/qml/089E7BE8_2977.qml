import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import MaterialPanel

import VECreator



import FusionUI

import GeneralBizUI

LVWindow {

    id: root

    

    property var webModel : null

    property real minimumVirtualWidth: 800

    property real minimumVirtualHeight: 600



    Connections {

        target: webModel

        function onDarken(value) {

            let pWin = root.transientParent

            if (pWin && pWin !== null) {

                if (value) {

                    pWin.darken()

                } else {

                    pWin.cancelDarken()

                }

            }

        }

    }

    modality: Qt.NonModal

    flags: Qt.Dialog | Qt.WindowStaysOnTopHint



    width: minimumVirtualWidth

    height: minimumVirtualHeight

    minimumHeight: minimumVirtualHeight

    minimumWidth: minimumVirtualWidth

    movable: true

    resizable: false

    showMinBtn: false

    showMaxBtn: true

    enableFixMacBackgroundColor: true

    interceptClose: true // Intercept the closing event and trigger attemptClose

    

    function onWindowScreenChanged() {

        var screen = root.screen;

        var w = screen.width * 0.8;

        var h = screen.height * 0.8;

        mainWindow.width = w > minimumVirtualWidth ? w : minimumVirtualWidth;

        mainWindow.height = h > minimumVirtualHeight ? h : minimumVirtualHeight;

        mainWindow.x = screen.virtualX + (screen.width - mainWindow.width) / 2;

        mainWindow.y = screen.virtualY + (screen.height - mainWindow.height) / 2;

    }



    

    LVWindow.TitleBar {

        id: titleBar

    }

    

    Rectangle {

        id: bkItem

        anchors.fill: parent

        anchors.topMargin: titleBar.height

        anchors.leftMargin: 1

        anchors.rightMargin: 1

        anchors.bottomMargin: 1

        color: "#2c2b28"

    }



    // Web Controls

    WebViewItem {

        id: webItem

        anchors.fill: bkItem

        anchors.topMargin: 0

        anchors.leftMargin: 1

        anchors.rightMargin: 1

        anchors.bottomMargin: 1

        bkColor: "#2c2b28"

        sourceUrl: ""



        function onRealClosed() {

            webItem.realClosed();

        }



        LoadTipPanel {

            id: loadingImage

            loadingText: i18n.tr("loading")

            failLoadingText: i18n.tr("pc_failed_to_load")

            isLoading: WebViewItem.Loading === webItem.loadingState

            visible: WebViewItem.LoadEnd !== webItem.loadingState

            onSignalRetry: {

                webItem.reload()

            }

        }



         Component.onCompleted: {

             root.closing.connect(onRealClosed);

        }

    }

    

    onAttemptClose: {

        if (webModel) {

            webModel.onDialogClosing()

        }

    }



    onWebModelChanged: {

        if (webModel) {

            webModel.initWebViewItem(webItem);

        }

    }

}


