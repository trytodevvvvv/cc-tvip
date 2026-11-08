import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import Purchase

import VECreator

import MaterialPanel

import GeneralBizUI







LVCollectionItemView {

    id: root

    color:LVColor.Clear

    highlightColor: LVColor.Clear

    property OnlineTiktokRefreshCellViewModel baseViewModel: OnlineTiktokRefreshCellViewModel{}

    property var parentItem: null



    QUIShapeRectangle {

        id: containroot

        // The overseas version of the import button is a dummy item

        anchors.fill:parent

        radius: 8

        color: mouseArea.containsMouse ? LVColor.White0A : LVColor.Alpha2W_White_002

        borderWidth: 1

        borderColor: LVColor.Alpha10W_White_01

        borderStyle: Qt.DashLine

        dashPattern: [1,3]

        



        Item{

            id: rect

            anchors.centerIn: parent

            width:loadImage.width+detail.width+4

            Image {

                id: loadImage

                source: "qrc:/MaterialPanel/resource/Sound/refresh.svg"

                width: 18

                height: width

                sourceSize: Qt.size(width * 2, height * 2)

                anchors{

                    left: rect.left

                    verticalCenter: rect.verticalCenter

                }

            }



            Text {

                id: detail

                text: i18n.tr("pc_refresh_list")

                color: LVColor.Text_Primary

                font: LVFont.ButtonRegular11

                anchors {

                    left: loadImage.right

                    leftMargin: 4

                    verticalCenter: rect.verticalCenter

                }

            }

        }



        MouseArea {

            id: mouseArea

            anchors.fill: parent

            hoverEnabled: true

            onClicked: {

                MusicPreviewControlViewModel.stopPlay()

                baseViewModel.refresh()

            }

        }

    }



}
