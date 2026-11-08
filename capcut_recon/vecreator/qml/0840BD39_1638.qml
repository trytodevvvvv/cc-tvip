eimport QtQuick

import QtQuick.Controls

import FusionUI



import VECreator

Item {

    id: root

    property string tipText: ""

    property bool useToolTip: true

    property string iconSource :  "qrc:/GeneralBizUI/resources/others/helptip.svg"

    property bool needChangeHoverCursorShape: true



    width: 10

    height: 10

    

    signal entered()

    signal exited()

    signal clicked()



    Image {

        id: helpBtn

        anchors.centerIn: parent

        width: 10

        height: 10

        source: root.iconSource

        sourceSize: Qt.size(width * 2, height * 2)

        antialiasing: true



        LVToolTip {

            id: tips

            anchors.fill: parent

            visible: root.useToolTip

            text: root.tipText

            needDelayShow: false

            canShowTips: true

            clickToShow: LVSystemInfo.isMobile

            needClickEvent: LVSystemInfo.isMobile

            onEntered: {

                root.entered()

            }

            onExited: {

                root.exited()

            }

            onClicked: {

                root.clicked()

            }

        }



        MouseArea {

            anchors.fill: parent

            cursorShape: root.needChangeHoverCursorShape ? Qt.PointingHandCursor : Qt.ArrowCursor

            enabled: !tips.visible

            hoverEnabled: enabled

            onEntered: {

                root.entered()

            }

            onExited: {

                root.exited()

            }

            onClicked: {

                root.clicked()

            }

        }

    }

}


