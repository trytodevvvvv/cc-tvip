import QtQml

import QtQuick

import QtQuick.Controls

import GeneralBizUI

import MaterialPanel

import VideoShare

import FusionUI



Item {

    id: root



    property var viewModel: VideoShareContainerViewModel{}

    property int sideMargin: vePlatform.isOSX() ? 0 : 2



    width: viewModel.containerWidth

    height: viewModel.containerHeight



    onParentChanged: {

        viewModel.onParentItemChanged()

    }



    WebViewItem {

        id: webItem



        anchors {

            top: parent.top

            bottom: parent.bottom

            left: parent.left

            right: parent.right

            leftMargin: root.sideMargin

            rightMargin: root.sideMargin

        }



        bkColor: LVColor.Black1

        sourceUrl: ""



        LoadTipPanel {

            id: loadingImage

            failLoadingText: i18n.tr("pc_failed_to_load")

            isLoading: WebViewItem.Loading === webItem.loadingState

            loadingText: i18n.tr("loading")

            visible: WebViewItem.LoadEnd !== webItem.loadingState // TODO update value



            onSignalRetry: {

                webItem.reload();

            }

        }

    }



    Component.onCompleted: {

        viewModel.setWebViewItem(webItem)

    }

}
