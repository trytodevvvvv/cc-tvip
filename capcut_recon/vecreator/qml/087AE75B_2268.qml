import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import VECreator



Rectangle {

    id: root

    

    property bool showTips: false  // Controls whether it is loading more. false: Load more; ture: Switch the previous page/next page

    property bool isLoading: false

    property bool isLoadFailed: false

    property bool isHeader: false

    property string tips: isHeader ? i18n.tr("pc_material_scroll_previous"): i18n.tr("pc_material_scroll_next")

    

    color: LVColor.Clear

    

    signal retry()

    // Loading prompts

    AnimatedImage {

        id: loadingImage

        visible: root.isLoading && !isLoadFailed

        anchors {

            top: parent.top

            topMargin: isHeader? 12: (showTips ? 0:4)

            horizontalCenter: parent.horizontalCenter

        }

        width: 15

        height: 11.5

        playing: loadingImage.visible

        asynchronous: true

        source: "qrc:/GeneralBizUI/resources/windows/loading_more.gif"

    }

    // Non-failure prompt (Loading & Not loading)

    Text {

        id: tipsText

        visible: root.showTips && !isLoadFailed

        anchors {

            top: loadingImage.visible ? loadingImage.bottom : parent.top

            topMargin: 4

            horizontalCenter: parent.horizontalCenter

        }

        width: implicitWidth

        text: root.tips

        font: LVFont.OverlineRegular10

        color: LVColor.Grey1

        horizontalAlignment: Text.AlignHCenter

        enabled: false

    }

    // Loading failed display

    Text {

        id: loadFailedText

        visible: isLoadFailed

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

            retry()

        }

    }





}


