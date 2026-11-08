import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import HomeScene

import VECreator



LVWindow {

    id: root



    property bool closeOnEsc: true

    property bool makeParentWindowDark: true

    modality: {

        if (LVSystemInfo.isMac)

            return Qt.ApplicationModal;

        return Qt.WindowModal;

    }

    movable: false

    resizable: false

    showCloseBtn: false

    showMaxBtn: false

    showMinBtn: false

    deleteOnClose: true

    // Minimum 142, the maximum is determined by the number of texts issued by the server

    fixedHeight: Math.max(142, 32 + dialogName.height + 8 + planTextRect.height + 24 + agreeBtn.height + 16)

    fixedWidth: 352

    showable: !AutoTestConfig.closePopup

    property string tittleContent: ""

    property string planTextContent: ""

    property string confirmBtnContent: ""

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

            text: tittleContent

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

                text: planTextContent

                font: LVFont.ButtonRegular11

                color: LVColor.Grey2

                wrapMode: Text.WordWrap

                width:320

            }

        }



        LVButton {

            id: agreeBtn

            enabled: true

            primary: true

            text: confirmBtnContent

            anchors {

                right:parent.right

                rightMargin: 16

                bottom: parent.bottom

                bottomMargin: 16

            }



            onClicked: {

                root.close()

            }

        }

    }

}


