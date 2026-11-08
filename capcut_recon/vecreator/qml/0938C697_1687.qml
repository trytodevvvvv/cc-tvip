import QtQuick

import QtQuick.Layouts

import GeneralBizUI

import Export

import FusionUI

import VECreator

import account_service

import VideoShare



Item {

    id: root

    property var viewModel: TikTokStudioShareViewModel {}

    height: row.height + subTitle.implicitHeight

    width: parent.width



    RowLayout {

        id: row

        width: parent.width

        height: 16

        spacing: 2

        LVSVGImage {

            id: icon

            width: 12

            height: 12

            source: "qrc:/VideoShare/resources/cc/export_tiktok_icon.svg"

            anchors.verticalCenter: parent.verticalCenter

        }



        VETextWithTip {

            id: title

            text: viewModel.tiktokStudioTitle

            font: LVFont.ButtonSemibold11

            color: LVColor.White0_Text_Primary

            visible: text !== ""

            anchors.verticalCenter: icon.verticalCenter

            Layout.fillWidth: true

        }



        LVSVGImage {

            id: jumpIcon

            width: 16

            height: 16

            source: "qrc:/VideoShare/resources/cc/open_arrow.svg"

        }



    }

            

    VETextWithTip {

        id: subTitle

        text: viewModel.tiktokStudioSubtitle

        font: LVFont.SubtitleRegular10

        color: LVColor.Text_Tertiary

        visible: text !== ""

        anchors.left: parent.left

        anchors.top: row.bottom

    }





    MouseArea {

        id: mouseArea

        hoverEnabled: true

        anchors.fill: parent

        onClicked: {

            if (viewModel) {

                viewModel.openUploadWebsite();

            }

        }

    }

}


