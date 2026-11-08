[import QtQuick

import GeneralBizUI

import FusionUI

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects



Rectangle {

    id: root

    property int maxWidth: 180

    width: loadingLayout.width

    height: 32

    radius: 4

    color: LVColor.Alpha50B_Black_05



    RowLayout {

        id: loadingLayout

        spacing: 4

        width: Math.min(root.maxWidth, implicitWidth)

        height: 32



        Item {

            Layout.preferredWidth: 8

        }



        Image {

            id: loading_image

            source: "qrc:/MaterialPanel/resource/Base/loading.svg"

            Layout.preferredWidth: 18

            Layout.preferredHeight: 18

            Layout.alignment: Qt.AlignVCenter

            sourceSize: Qt.size(width * 2, height * 2)

            NumberAnimation {

                id:loadingAnimation

                running: root.visible

                loops: Animation.Infinite

                target: loading_image

                from: 0

                to: 360

                property: "rotation"

                duration: 1000

            }

        }



        Text {

            id: textTip

            text: i18n.tr("loading")

            color: LVColor.Text_Primary

            font: LVFont.OverlineRegular10

            elide: Text.ElideRight

            Layout.fillWidth: implicitWidth >= parent.width

            Layout.fillHeight: true

            verticalAlignment: Text.AlignVCenter

        }



        Item {

            Layout.preferredWidth: 8

        }

    }

}
