import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import ArticleVideo

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI



LVWindow{

    id: root

    fixedHeight: 492

    fixedWidth: 338

    interceptClose: true

    modality: Qt.ApplicationModal

    showCloseBtn: false

    showMaxBtn: false

    showMinBtn: false

    movable: false

    color: LVColor.Black1



    property bool isFirstEnter: true

    property GuideViewModel webViewModel: GuideViewModel{}



    onAttemptClose: {

        root.realClose();

    }



    WebViewItem {

        id: web

        visible: true

        bkColor: LVColor.Black1

        width: 339 

        height: 493 



        function onRealClosed() {

            web.realClosed();

        }



        Component.onCompleted: {

            if(webViewModel) {

                webViewModel.setWin(root) 

                webViewModel.setWebViewItem(web)

            }



            root.closing.connect(onRealClosed)

        }

        LoadTipPanel {

            id: loading

            failLoadingText: i18n.tr("pc_failed_to_load")

            isLoading: WebViewItem.Loading === webItem.loadingState

            loadingText: i18n.tr("loading")

            visible: WebViewItem.LoadEnd !== webItem.loadingState

        }

    }

}


