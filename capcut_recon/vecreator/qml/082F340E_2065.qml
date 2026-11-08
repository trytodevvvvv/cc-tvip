import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import HomeScene

import VECreator



LVModalDialog {

    id: root

    movable: false

    resizable: false

    showCloseBtn: false

    showMaxBtn: false

    showMinBtn: false

    deleteOnClose: true

    fixedHeight: Math.max(142, 32 + dialogName.height + 8 + planTextRect.height + 24 + confirmBtn.height + 16)

    fixedWidth: 352

    

    property string titleText: ""

    property string contentText: ""

    property string buttonText: ""

    

    signal sigClosed()

    Item {

        id:contentItem

        anchors {

            top:parent.top

            left:parent.left

            right:parent.right

            bottom:parent.bottom

            margins:16

        }



        Text {

            id: dialogName

            text: titleText

            font: LVFont.H5Headline16

            wrapMode: Text.WordWrap

            color: LVColor.White0

            width:320

        }



        Rectangle {

            id :planTextRect

            height:planText.implicitHeight

            anchors {

                top:dialogName.bottom

                topMargin:8

            }

            Text {

                id: planText

                text: contentText

                font: LVFont.ButtonRegular11

                color: LVColor.Grey2

                wrapMode: Text.WordWrap

                width:320

                textFormat: Text.RichText

                onLinkActivated: function (link) {

                    Qt.openUrlExternally(link)

                }

            }

        }



        LVButton {

            id: confirmBtn

            enabled: true

            primary: true

            text: buttonText

            anchors {

                right:parent.right

                rightMargin: 16

                bottom: parent.bottom

                bottomMargin: 16

            }



            onClicked: {

                root.close()

                root.sigClosed()

            }

        }

    }

}


