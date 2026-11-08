import QtQuick

import QtQuick.Shapes

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import Material





Rectangle {

    id : root

    color: LVColor.White0A //LVColor.Fill_Background_Level2

    radius: 4

    signal clickedButton()

    property bool miniModel: false

    property alias directionIconUrl: directionView.source

    Row {

        id: middle_container

        anchors.fill: parent

        anchors.leftMargin:6

        spacing:2



        Rectangle {

            id: importBtn

            width: 12

            height: width

            radius: 6

            color: LVColor.Brand_Primary_Default

            anchors.verticalCenter: parent.verticalCenter



            Image {

                source: "qrc:/MaterialPanel/resource/Media/addMedia.svg"

                anchors.fill: parent

                sourceSize: Qt.size(width * 2, height * 2)

            }

        }



        Text {

            id: importText

            font: LVFont.ButtonSemibold11

            visible: !root.miniModel

            text: i18n.tr("pc_import")

            color: LVColor.Grey5

            anchors.verticalCenter: parent.verticalCenter

        }



        Image {

            id: directionView

            visible: !root.miniModel

            anchors.verticalCenter: parent.verticalCenter

            height: 16

            width: 8

            sourceSize: Qt.size(8, 16)

        }

    }





    MouseArea {

        anchors.fill:parent

        onClicked: {

            root.clickedButton()

        }

    }



    onMiniModelChanged: {

        if (root.miniModel) {

            root.width = 24;

        }

        else {

            root.width = 36 + importText.implicitWidth

        }

    }





}
