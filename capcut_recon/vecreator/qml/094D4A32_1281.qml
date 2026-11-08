import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview



Item{

    id: root

    signal sigEmptyRightClick()

    property alias text: textEmpty.text

    property alias textItem: textEmpty



    Image {

        id: image

        width: 96

        height: 96

        source: LVColor.Color_Mode !== 2 ? "qrc:/HomeScene/resources/no_backuped.svg" : "qrc:/HomeScene/resources/no_backuped_light.svg"

        sourceSize: Qt.size(width, height)

        anchors.horizontalCenter: parent.horizontalCenter

        anchors.bottom: textEmpty.top

        anchors.bottomMargin: 8

    }



    // No files have been uploaded yet

    Text {

        id: textEmpty

        color: LVColor.Text_Placeholder

        font: LVFont.SubtitleRegular12

        text: i18n.tr("no_files_uploaded_yet")

        anchors.horizontalCenter: image.horizontalCenter

        anchors.verticalCenter: parent.verticalCenter

    }



    MouseArea {

        id: rightclickMouseArea

        anchors.fill: root

        acceptedButtons: Qt.RightButton

        onClicked: {

            if (mouse.button == Qt.RightButton) {

                sigEmptyRightClick()

            }

        }

    }

}


