Bimport QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import FusionUI

import VECreator

import MaterialPanel

import GeneralBiz



Rectangle{

    id: root



    property alias tipText: tip.text

    property alias tipEnabled: tip.enabled



    width: 22

    height: 22

    radius: 4



    signal clicked



    property color defaultColor: LVColor.Fill_Button_Level3

    property color hoveredColor: LVColor.Fill_Button_Level4

    property color activedColor: LVColor.Alpha20B_Black_020

    property color disabledColor: LVColor.Alpha4W_White_004

    property bool down: tip.pressed

    property bool hovered: tip.hovered

    color: enabled ? (down ? activedColor : (hovered ? hoveredColor : defaultColor) ) : disabledColor



    Image{

        id: downloadIcon

        source: "qrc:/FunctionPanel/resources/AIGC/download.svg"

        width: 16; height: 16

        sourceSize: Qt.size(48, 48)

        anchors.centerIn: parent

        opacity: root.enabled ? 1 : 0.3

    }

    LVToolTip{

        id: tip

        anchors.fill: parent

        mouseCursorShape: Qt.PointingHandCursor

        needClickEvent: true

        text: i18n.tr("pc_ai_remix_save_btn")

        onClicked: {

            root.clicked()

        }

    }

}
