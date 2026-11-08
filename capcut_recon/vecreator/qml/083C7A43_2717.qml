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

LVWindow {

    id: webRoot



    property alias sourceUrl: webItem.sourceUrl

    property var webModel

    property var webviewMargin: 0

    property var webviewColor: "#FFFFFF"

    property alias scene: webItem.scene

    property bool darkParentWindow: false // Does the parent window need to be darker?



    deleteOnClose: false    // Currently, there are more cases of reusable use in this window in the code. Please don't deleteOnClose for the time being

    enableFixMacBackgroundColor: true

    // desktopAvailableHeight is the total height when arranged up and down on the dual screen. Use Height directly, 40 as the taskbar height.

    fixedHeight: Screen.height > (720 + 40) ? 720 : 620

    fixedWidth: 960

    modality: Qt.ApplicationModal

    resizable: false

    visible: false

    title: webRoot.title === "" ? webItem.title : webRoot.title

    onVisibleChanged: {

        if (!darkParentWindow) {

            return;

        }

        let parentWindow = this.transientParent ? this.transientParent : (this.parent ? this.parent.Window.window : null);

        if (parentWindow !== null) {

            if (visible) {

                parentWindow.darken();

            } else {

                parentWindow.cancelDarken();

            }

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

            if (webModel) {

                webModel.setWebViewItem(webItem);

            }

            webRoot.closing.connect(onRealClosed);

        }



        onTitleChanged: {

            console.log("zdx webItem:" + webItem.title)

            webRoot.title = (webRoot.title === "" ? webItem.title : webRoot.title)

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


