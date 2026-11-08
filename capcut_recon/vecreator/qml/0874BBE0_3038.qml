 2023 Bytedance All rights reserved.

 **************************************************************************/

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

    //property alias sourceUrl: webItem.sourceUrl

    property real minimumVirtualHeight: 704

    property real minimumVirtualWidth: 1056

    

    title: i18n.tr("pc_store_material")



    width: minimumVirtualWidth

    height: minimumVirtualHeight

    minimumHeight: minimumVirtualHeight

    minimumWidth: minimumVirtualWidth

    modality: Qt.NonModal

    movable: true

    resizable: true

    showMinBtn: true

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

    

    // Web Controls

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

            loadingText: i18n.tr("loading")

            failLoadingText: i18n.tr("pc_failed_to_load")



            isLoading: !root.webModel.loadCompleted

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



    /*

    onHeightChanged: {

        let availableHeight = Screen.desktopAvailableHeight

        console.log("[MaterialStoreWindow.qml] avail height: " + availableHeight + ", width: " + root.height)

        if (root.height > availableHeight) {

            root.webViewHeight = availableHeight - titleBar.height

        }

    }



    onWidthChanged: {

        let availableWidth = Screen.desktopAvailableWidth

        console.log("[MaterialStoreWindow.qml] avail width: " + availableWidth + ", width: " + root.width)

        if (root.width > availableWidth) {

            root.webViewHeight = availableWidth

        }

    }

     */

}


