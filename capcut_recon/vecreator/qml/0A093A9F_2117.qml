Dimport QtQuick

import QtQuick.Controls

import FusionUI

import MarketingVideo

import GeneralBizUI



LVModalDialog {

    id: root



    property MarketingVideoController controller: null



    deleteOnClose: true

    fixedHeight: 500

    fixedWidth: 338



    Column {

        spacing: 16

        width: parent.width

        y: 16



        Text {

            id: titleText

            color: LVColor.White00

            height: 28

            horizontalAlignment: Text.AlignHCenter

            text: i18n.tr("jianying_promo_pc_intro_title")



            font {

                pixelSize: 20

                weight: Font.Bold

            }

            anchors {

                left: parent.left

                right: parent.right

                leftMargin: 16

                rightMargin: 16

            }

        }

        Text {

            id: descText

            color: LVColor.Grey2

            height: 40

            horizontalAlignment: Text.AlignHCenter

            text: i18n.tr("jianying_promo_pc_intro_desc")

            wrapMode: Text.Wrap



            font {

                pixelSize: 14

                weight: Font.Bold

            }

            anchors {

                left: parent.left

                right: parent.right

                // topMargin: 8

                leftMargin: 16

                rightMargin: 16

            }

        }



        AnimatedImage {

            height: 328

            source: "qrc:/MarketingVideo/resources/marketing_video_intro.webp"

            width: parent.width

            asynchronous: AbTestConfigSettings.enableAnimatedImageAsync

        }



        LVButton {

            anchors.horizontalCenter: parent.horizontalCenter

            implicitWidth: Math.max(100, contentRowImplicitWidth + 8)

            primary: true

            text: i18n.tr("jianying_promo_pc_intro_button")



            onClicked: {

                console.info("gudie window confirm clicked")

                controller?.guideWindowConfirm()

                root.close();

            }

        }

    }

}


