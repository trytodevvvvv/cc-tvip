import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import HomeScene

import VECreator



import GeneralBizUI

Popup {

    property BrandKitPlaceHolderItemViewModel itemViewModel: null

    property BrandKitViewModel brandKitViewModel: null

    property string colorTitle: ""



    id: root

    modal: true

    focus: true

    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    padding: 12

    implicitHeight: CAPCUT ? 404 : 374

    implicitWidth: 264



    background: Rectangle {

        color: LVColor.Black0

        radius: 8

        Rectangle {

            anchors.fill: parent

            anchors.margins: 1

            border.color: LVColor.White0A

            color: LVColor.Clear

            radius: parent.radius - 1

        }

    }

    contentItem: Item {



        VEColorPicker {

            id: palette

            // sliderMargin: 14

            // colorInputMargin: 14

        }



        TextField {

            id: inputFileName

            clip: true

            visible: CAPCUT

            background: Rectangle {

                color: LVColor.Black5

                radius: 4

            }

            anchors.right: parent.right

            anchors.left: parent.left

            anchors.top: palette.bottom

            anchors.topMargin: 8

            height: 22

            color: LVColor.White00

            font: LVFont.ButtonRegular11

            selectByMouse: true

            selectedTextColor: LVColor.Indigo0

            selectionColor:  LVColor.White0

            verticalAlignment: Qt.AlignVCenter

            maximumLength: 50

            placeholderText: i18n.tr("pc_brand_color_name")

            placeholderTextColor: LVColor.Grey1

            Component.onCompleted: {



            }

            onTextChanged: {

                let emojireg = text;

                let re = RegExp(/([\\/:*?\"<>|\n])/, 'g');

                if (emojireg.search(re) !== -1) {

                    emojireg = emojireg.replace(re, '');

                }



                //emojireg = emojireg.replace(new RegExp(/(\u00a9|\u00ae|[\u2000-\u2011]|[\u201f-\u3000]|[\u3012-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff]|[\\/:*?\"<>|])/, 'g'), '')

                text = emojireg;

                root.colorTitle = text;

            }

        }





        Row {

            layoutDirection: LVSystemInfo.isWin ? Qt.LeftToRight : Qt.RightToLeft

            spacing: 8

            width: 152

            height: 24

            anchors.right: parent.right

            anchors.top: CAPCUT ? inputFileName.bottom : palette.bottom

            anchors.topMargin: 16

            LVButton {

                anchors.verticalCenter: parent.verticalCenter

                primary: true

                text: i18n.tr("college_add")

                width: 72

                onClicked: {

                    itemViewModel.confirmColor(palette.selectColor, root.colorTitle);

                    root.close()

                }

            }

            LVButton {

                anchors.verticalCenter: parent.verticalCenter

                text: i18n.tr("brand_cancel_duplicate")

                width: 72

                onClicked: {

                    root.close()

                    itemViewModel.uploadBuriedPointColorPopup("cancel",palette.selectColor)

                }

            }

        }



        Component.onCompleted: {

            brandKitViewModel?.handleHitOnTitleBar(this)

        }

    }



    onVisibleChanged: {

        if (visible) {

            palette.initColor("#000000")

            palette.refreshColorPickItemPostion()

            palette.refreshColorSliderItemPosition()

            palette.colorShowTypeIndex = 0

            if (CAPCUT) {

                inputFileName.text = ""

            }

            background.height = implicitHeight

            background.width = implicitWidth

        }

    }

}


