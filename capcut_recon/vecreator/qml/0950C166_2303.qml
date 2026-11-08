import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview



Item {

    id: root

    width: 120

    height: 98

    

    property BrandKitPlaceHolderItemViewModel itemViewModel: null

    property BrandKitViewModel brandKitViewModel: null

    property bool hasUploadPermission: brandKitViewModel?.hasManagePermission ?? false

    property bool isLimit: itemViewModel ? itemViewModel.isLimit : true

    

    Rectangle {

        id: content

        width: 120

        height: 80

        radius: 8

        color: mouseArea.containsMouse && !isLimit ? LVColor.White0A : LVColor.Alpha4W

        

        Image {

            id: cover

            source: itemViewModel ? itemViewModel.coverPath : ""

            width: 46

            height: 36

            sourceSize: Qt.size(width, height)

            smooth: false

            asynchronous: true

            anchors.verticalCenter: content.verticalCenter

            anchors.horizontalCenter: content.horizontalCenter

            visible: !mouseArea.containsMouse

        }

        

        Text {

            id: hoverText

            visible: mouseArea.containsMouse

            width: 60

            anchors.verticalCenter: content.verticalCenter

            anchors.horizontalCenter: content.horizontalCenter

            text: isLimit ? i18n.tr("supports_uploading_most_percent_one_two").arg(itemViewModel.limitCount).arg(itemViewModel.typeName)

                : i18n.tr("upload_brand_percente").arg(itemViewModel.typeName)

            font: LVFont.OverlineRegular10

            color: LVColor.Text_Primary

            wrapMode: Text.WordWrap

            horizontalAlignment: Text.AlignHCenter

        }

        

        MouseArea {

            id: mouseArea

            anchors.fill: parent

            hoverEnabled: true

            onClicked: {

                if (hasUploadPermission) {

                    itemViewModel.click()

                } else if (!hasUploadPermission) {

                    // A pop-up pop-up window appears when clicking to upload a character from overseas

                    itemViewModel.showMemberAlertWindow()

                }

            }

        }

    }

}


