import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import PersonalPage

Item {

    id: root

    

    property PersonalLoadMoreViewModel viewModel: null



    Text {

        id: noMoreDataText

        visible: viewModel ? viewModel.loadStatus === PersonalPageProperty.LoadingStatus.Empty : false

        anchors {

            top: parent.top

            topMargin: 4

            horizontalCenter: parent.horizontalCenter

        }

        width: implicitWidth

        text: i18n.tr("pc_no_more")

        font: LVFont.SubtitleSemibold12

        color: LVColor.Grey3

        horizontalAlignment: Text.AlignHCenter

        enabled: false

    }

    

    Text {

        id: loadFailedText

        visible: viewModel ? viewModel.loadStatus === PersonalPageProperty.LoadingStatus.Fail : false

        anchors {

            top: parent.top

            topMargin: 4

            horizontalCenter: parent.horizontalCenter

        }

        width: implicitWidth

        text: "<p>%1<a style='color:%2' href=\"retry\">%3</a></p>".arg(i18n.tr("loading_unsuccessful_n")).arg(LVColor.Brand_Primary_Default).arg(i18n.tr(LVSystemInfo.isMobile ? "click_to_try_again_pad" : "click_to_try_again"))

        textFormat: Text.RichText

        color: LVColor.Text_Primary

        font: LVFont.SubtitleRegular12

        wrapMode: Text.Wrap

        

        onLinkActivated: {

            viewModel?.sigLoadMoreClicked();

        }

    }

    

    AnimatedImage {

        id: loadingImage

        visible: viewModel ? viewModel.loadStatus === PersonalPageProperty.LoadingStatus.Loading : false

        anchors {

            top: parent.top

            topMargin: 2

            horizontalCenter: parent.horizontalCenter

        }

        width: 30

        height: 23

        playing: visible

        asynchronous: true

        source: "qrc:/GeneralBizUI/resources/windows/loading_more.gif"

    }

}


