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

    title: i18n.tr("pc_scene_title_reference_image");

    width: 724

    height: 592

    movable: true

    resizable: false

    showMinBtn: false

    showMaxBtn: false

    enableFixMacBackgroundColor: true

    interceptClose: true

    modality: Qt.ApplicationModal

    showCloseBtn: true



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

    

    LVWindow.TitleBar {

        id: titleBar

    }

    

    // Web Controls

    WebViewItem {

        id: webItem

        anchors.fill: parent

        anchors.topMargin: titleBar.height

        bkColor: LVColor.Fill_Background_Level3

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


