@import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import FusionUI

import GeneralBiz



LVModalDialog {

    id: root

    fixedWidth: 720

    fixedHeight: proCard.height + 147

    showCloseBtn: true

    enableFixMacBackgroundColor: LVSystemInfo.isMac || LVSystemInfo.isWin11

    property ExportWatermarkDialogViewModel viewModel: null

    property real cardWidth: 330

    property real margin: 24

    LVWindow.TitleBar {

        id: titleBar

        color: LVColor.Fill_Background_Level4

        Text {

            text: i18n.tr("pc_export")

            font.pixelSize: 11

            font.weight: Font.Medium

            color: LVColor.Text_Primary

            anchors.centerIn: parent

        }

    }



    Text {

        id: titleText

        text: i18n.tr("pc_watermark_title")

        font.pixelSize: 20

        font.weight: Font.Bold

        width: parent.width - 2 * root.margin

        horizontalAlignment: Text.AlignHCenter

        wrapMode: Text.WordWrap

        anchors {

            horizontalCenter: parent.horizontalCenter

            top: titleBar.bottom

            topMargin: 32

        }

        color: LVColor.Text_Primary

    }



    RowLayout {

        id: cardLayout

        spacing: 12

        anchors {

            top: titleText.bottom

            topMargin: 32

            horizontalCenter: parent.horizontalCenter

        }



        ExportWaterMarkRightsCard {

            id: freeCard

            width: root.cardWidth

            height: proCard.height

            showWaterark: true

            coverPreviewImage: root.viewModel.coverImagePath

            coverCanvasRatio: root.viewModel.canvasRatio

            rightsText: viewModel.freeRightsTitle

            rightsTitleColor: LVColor.Text_Tertiary

            rightsTitle: i18n.tr("Free")

            rightsIcon: ""

            buttonText: i18n.tr("pc_watermark_free_btn")

            rightsIconVisible: false

            rightsListData: viewModel.freeRightsInfo

            onClickExportButton: {

                root.viewModel.clickExport(false)

            }

        }



        ExportWaterMarkRightsCard {

            id: proCard

            width: root.cardWidth

            coverPreviewImage: root.viewModel.coverImagePath

            coverCanvasRatio: root.viewModel.canvasRatio

            rightsText: viewModel.proRightsTitle

            rightsTitleColor: "#A585FF"

            rightsTitle: i18n.tr("Pro")

            rightsIcon: "qrc:/Export/resources/svip_icon.svg"

            rightsIconVisible: true

            buttonText: i18n.tr("pc_watermark_pro_btn")

            isVipCard: true

            rightsListData: viewModel.proRightsInfo

            onClickExportButton: {

                root.viewModel.clickExport(true)

            }

        }

    }

}


