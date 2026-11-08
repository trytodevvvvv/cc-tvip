import QtQuick

import QtQuick.Controls

import FusionUI

import FeedFlow



Item {

    id: rootCard



    // property var viewModel  // TemplateSearchDataPanelViewModel, DraftTemplatePageControl

    height: 74



    Rectangle {

        anchors.fill: parent

        color: LVColor.Alpha4W_White_004

        radius: 8

        

        Item {

            id: textItem

            anchors {

                verticalCenter: parent.verticalCenter

                left: parent.left

                leftMargin: 16

                right: clickBtn.left

                rightMargin: 12

            }



            Column {

                spacing: 4

                anchors.verticalCenter: parent.verticalCenter



                Text {

                    text: i18n.tr("pc_redeem_code_banner_title") // "Redeem your code"

                    color: LVColor.White0

                    font: LVFont.H5Headline16

                }



                Text {

                    text: i18n.tr("pc_redeem_code_banner_desc") // "Use a code or gift card to activate your subscription."

                    color: LVColor.Grey2

                    font: LVFont.ButtonRegular11

                }

            }

        }



        LVButton {

            id: clickBtn

            anchors.right: parent.right

            anchors.rightMargin: 16

            anchors.verticalCenter: parent.verticalCenter



            primary: true

            // width: text.

            height: 24

            text: i18n.tr("pc_redeem_code_banner_btn")

            onClicked: {

                FeedFlowUtils.openRedeemCodeWindow()

            }

        }

    }



    onVisibleChanged: {

        if (visible) {

            FeedFlowUtils.trackSearchGenerateAdPlacementEvent("show")

        }

    }

}
