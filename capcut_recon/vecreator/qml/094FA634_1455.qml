import QtQuick

import QtQuick.Controls

import FusionUI



import HomeScene

Item {

    id: root

    property int radius: 8 



    Rectangle {

        id: hightlightPenetrateRect

        anchors.fill: parent

        color: "#242425"

        radius: root.radius

        EMRoundedImage {

            radius: root.radius

            color: "#242425"

            width: 72

            height: parent.height

            contentImage: Image {

                id: bkgImage

                source: "qrc:/HomeScene/resources/hightlight_penetrate.png"

                smooth: true

                asynchronous: true

            }

        }

    }



    Column {

        x: parent.x + 40

        anchors {

            verticalCenter: parent.verticalCenter

        }

        Text {

            color: "#EDF0FD"

            opacity: 0.5

            font: LVFont.OverlineRegular10

            width: 115

            text: HighlightPenetrateViewModel.tipsTitle

            elide: Text.ElideRight

        }

        Text {

            color: "#D4D4D4"

            font: LVFont.SubtitleSemibold12

            width: 115

            text: HighlightPenetrateViewModel.tipsSubTitle

            elide: Text.ElideRight

        }

    }



    MouseArea {

        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        onClicked: {

            HighlightPenetrateViewModel.showHighlightPenetrate();

        }

    }

}
