import QtQuick

import QtQuick.Controls

import FusionUI

import MaterialPanel



LVModalDialog {

    id: root

    property string introGifUrl: ""



    deleteOnClose: false

    fixedHeight: 492

    fixedWidth: 338



    LVButton {

        height: 32

        iconUrl: "qrc:/ArticleVideo/resources/aiarticlevideo_guide_dialog_close.svg"

        normalBackgroundColor: LVColor.Clear

        pressedBackgroundColor: LVColor.Clear

        width: 32



        Component.onCompleted: {

            root.helper.addTitleBarExcludeItem(this);

        }

        onClicked: {

            root.close();

        }



        anchors {

            right: parent.right

            top: parent.top

        }

    }

    Column {

        spacing: 16

        width: parent.width

        y: 16



        Text {

            color: LVColor.White00

            height: 42

            horizontalAlignment: Text.AlignHCenter

            text: i18n.tr("text_to_video")



            font {

                pixelSize: 24

                weight: Font.Bold

            }

            anchors {

                left: parent.left

                margins: 16

                right: parent.right

            }

        }



        Item {

            width: parent.width

            height: 353



            Rectangle {

                id: loadingContainer

                anchors.fill: parent

                color: "#262626"

                visible: animatedImage.status !== Image.Ready

                

                LoadTipPanel {

                    id: loadingImage

                    anchors.fill: parent

                    color: "#262626"

                    loadingText: i18n.tr("pc_digital_loading")

                    visible: animatedImage.status !== Image.Ready

                    isLoading: animatedImage.status !== Image.Ready

                }

            }



            AnimatedImage {

                id: animatedImage

                anchors.fill: parent

                source: introGifUrl

                visible: status === Image.Ready

            }

        }



        LVButton {

            anchors.horizontalCenter: parent.horizontalCenter

            implicitWidth: Math.max(100, contentRowImplicitWidth + 8)

            primary: true

            text: i18n.tr("pc_copywriting_start")



            onClicked: {

                root.close();

            }

        }

    }

}


