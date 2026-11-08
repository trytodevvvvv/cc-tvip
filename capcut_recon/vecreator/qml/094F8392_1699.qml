import QtQuick

import QtQuick.Controls

import FusionUI



import VECreator

import HomeScene



Item {

    id: root

    width: 100

    height: 100



    property QtObject dataViewModel: null

    property bool transferEnable : !HomePageViewModel.draftTransfering

    signal clicked();



    Rectangle {

        id: iconItem

        width: 72

        height: width

        radius: width / 2

        color: transferEnable && iconItemArea.pressed ? LVColor.Black2 : LVColor.White0A

        anchors {

            horizontalCenter: parent.horizontalCenter

            top: parent

        }

        Image {

            anchors.centerIn: parent

            source: dataViewModel.deviceIcon

            width: 40

            height: 40

            smooth: false

            asynchronous: true

        }

        LVToolTip {

            id: disbale_transfer_tip

            anchors.fill: parent

            visible: !transferEnable

            text: i18n.tr("transfer_not_again")

        }

        MouseArea {

            id: iconItemArea

            anchors.fill: parent

            onClicked: {

                if (transferEnable)

                    root.clicked();

            }

        }

    }



    Text {

        id: titleLabel

        height: 18

        width: parent.width

        text: dataViewModel.deviceName

        color: LVColor.White0

        font: LVFont.SubtitleSemibold12

        anchors.bottom: parent.bottom

        horizontalAlignment: Text.AlignHCenter

        elide: Text.ElideMiddle

        LVToolTip {

            id: titleToolTip

            anchors.fill: parent

            text: dataViewModel.deviceName

        }

    }

}


