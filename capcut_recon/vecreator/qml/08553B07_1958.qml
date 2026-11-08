import QtQuick

import FeedFlow

import FusionUI

import VECreator



Row {

    id: root



    readonly property color itemBackGroundColor: LVColor.Alpha10W_White_01

    property color itemTextColor: LVColor.Text_Primary

    property bool isCommerceTemplate: false

    property bool isNeedBuy: false  // Industry template non-buyer opens draft clip, expect to display locked icon + unpurchased copy, at this time isNeedBuy=true



    spacing: 2



    Rectangle {

        color: root.itemBackGroundColor

        height: 14

        radius: 2

        width: 28



        Row {

            anchors.centerIn: parent

            anchors.margins: 2

            spacing: 4



            Image {

                anchors.verticalCenter: parent.verticalCenter

                height: 12

                source: "qrc:/TimeLine/resources/Canvas/template_play.svg"

                sourceSize: Qt.size(width * 2, height * 2)

                width: 12

            }

            Image {

                anchors.verticalCenter: parent.verticalCenter

                height: 12

                source: "qrc:/TimeLine/resources/Canvas/template_lock.svg"

                sourceSize: Qt.size(width * 2, height * 2)

                width: 12

            }

        }

    }

    Rectangle {

        color: root.itemBackGroundColor

        height: 14

        radius: 2

        width: childrenRect.width + 4



        Text {

            anchors.left: parent.left

            anchors.leftMargin: 2

            anchors.verticalCenter: parent.verticalCenter

            color: root.itemTextColor

            font: LVFont.OverlineRegular10

            maximumLineCount: 1

            text: FeedFlowUtils.templateReplaceString(

                isCommerceTemplate ? (isNeedBuy ? i18n.tr("pc_template_unpurchased") : i18n.tr("pc_template_expired"))

                                   : i18n.tr("cut_same_style_has_expired"))

        }

    }

}


