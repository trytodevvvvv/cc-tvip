import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator



Item {

    id: root

    

    property LoadMoreItemViewModel viewModel: null

    

    anchors.fill: parent

    

    Text {

        id: noMoreDataText

        visible: viewModel ? (viewModel.loadStatus === LoadMoreItemViewModel.LoadSuccess && !viewModel.hasMoreData && viewModel.noMoreTipsEnable ) : false

        anchors.centerIn: parent

        width: implicitWidth

        text: i18n.tr("pc_no_more")

        font: LVFont.SubtitleSemibold12

        color: LVColor.Grey3

        horizontalAlignment: Text.AlignHCenter

        enabled: false

    }

    

    Text {

        id: loadFailedText

        visible: viewModel ? viewModel.loadStatus === LoadMoreItemViewModel.LoadFailed : false

        anchors.centerIn: parent

        width: implicitWidth

        text: "<p>%1<a style='color:%2' href=\"retry\">%3</a></p>".arg(i18n.tr("loading_unsuccessful_n")).arg(LVColor.Brand_Primary_Default).arg(i18n.tr(LVSystemInfo.isMobile ? "click_to_try_again_pad" : "click_to_try_again"))

        textFormat: Text.RichText

        color: LVColor.Text_Primary

        font: LVFont.SubtitleRegular12

        wrapMode: Text.Wrap

        

        onLinkActivated: {

            if (viewModel) {

                viewModel.loadMore()

            }

        }

    }

    

    AnimatedImage {

        id: loadingImage

        visible: viewModel ? viewModel.loadStatus === LoadMoreItemViewModel.Loading : false

        anchors.centerIn: parent

        width: 30

        height: 23

        playing: visible

        asynchronous: true

        source: "qrc:/GeneralBizUI/resources/windows/loading_more.gif"

    }

}


