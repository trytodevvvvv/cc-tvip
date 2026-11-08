import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI

import MaterialPanel

import GeneralBiz



LVModalDialog {

    id: root

    

    movable: false

    modality: Qt.ApplicationModal

    closeOnCtrlW: false

    closeOnEsc: false

    deleteOnClose: true

    showCloseBtn: false

    showMinBtn: false

    enableFixMacBackgroundColor: LVSystemInfo.isMac || LVSystemInfo.isWin11

    fixedHeight: 158

    fixedWidth: 352

    color: LVColor.Black0_BG_Level1



    Rectangle{

        anchors.fill: parent

        color: LVColor.Clear



        Text {

            id: titleText

            text: i18n.tr("pc_clipper_get_highlights_title")

            anchors.top: parent.top

            anchors.left: parent.left

            anchors.topMargin: 16

            anchors.leftMargin: 16

            //horizontalAlignment: Text.AlignHCenter

            width: parent.width

            font: LVFont.H5Headline16

            color: LVColor.White0

        }



        Text {

            id: reconfirmDetailText

            text:  i18n.tr("pc_clipper_get_highlights_info")

            //horizontalAlignment: Text.AlignHCenter

            wrapMode:Text.Wrap

            width : 320

            font: LVFont.OverlineRegular10

            color: LVColor.Grey2

            anchors.top: titleText.bottom

            anchors.left: titleText.left

            anchors.topMargin: 8

        }

        Item {

            id: reconfirmArea

            anchors.bottom: parent.bottom

            width: parent.width

            height: 58



            LVDialogButtonList {

                id: bottomBtns

                height: 24

                anchors.rightMargin: 0

                anchors.verticalCenter: parent.verticalCenter

                anchors.right: parent.right

                anchors.left: parent.left

                anchors.leftMargin: 16



                confirmBtnText: i18n.tr("pc_clipper_get_highlights_btn")

                cancelBtnText: i18n.tr("pc_clipper_get_highlights_cancel_btn")

                

                onCancelBtnClicked: {

                    close();

                    AIRoughCutController.onCancelBtnClicked();

                }

                onConfirmBtnClicked: {

                    close();

                    AIRoughCutController.onConfirmBtnClicked();

                }

            }

        }

    }



    Component.onCompleted: {

        root.startTimer = true;

    }

}


