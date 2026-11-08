import QtQuick



import VECreator

import FusionUI

Rectangle {

    id: root

    z: 10



    color: LVColor.Alpha50B_Black_05

    border.width: 1

    border.color: LVColor.White1A

    radius: 4

    Item {

        id: matchBeatWrapper



        property int marginWidth: highlightIcon.anchors.leftMargin + highlightMsg.anchors.leftMargin + highlightMsg.anchors.rightMargin

        property int contentWidth: highlightIcon.width + highlightMsg.implicitWidth + marginWidth



        visible: root.width >= highlightIcon.width + 16;

        anchors.horizontalCenter: parent.horizontalCenter

        height: parent.height

        width: contentWidth < root.width ? contentWidth : root.width

        Image {

            id: highlightIcon

            source: "qrc:/TimeLine/resources/MaterialReplacement/match_beats_highlight.svg"

            width: sourceSize.width

            height: sourceSize.height

            sourceSize: Qt.size(16, 16)

            anchors.left: parent.left

            anchors.leftMargin: highlightMsg.visible ? 8 : (parent.width - highlightIcon.width) / 2

            anchors.verticalCenter: parent.verticalCenter

        }

        Text {

            id: highlightMsg

            width: (matchBeatWrapper.contentWidth < root.width) ? highlightMsg.implicitWidth : (matchBeatWrapper.width - highlightIcon.width - matchBeatWrapper.marginWidth)

            font: LVFont.ButtonSemibold11

            color: LVColor.Text_Primary

            text: i18n.tr('pc_timeline_mark_material_auto')

            elide: Text.ElideRight



            anchors.verticalCenter: parent.verticalCenter

            anchors.left: highlightIcon.right

            anchors.leftMargin: 4

            anchors.rightMargin: 8

        }

    }

}


