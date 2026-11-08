import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI



import account_service

Column{

    id: emptyPage

    width: parent.width

    spacing: 12

    height: 72 + lab.lineCount * lab.lineHeight

    property alias text: lab.text

    LVSVGImage {

        width: 60

        height: 60

        source: "qrc:/MaterialPanel/resource/ai_sound/empty_ai_sound.svg"

        anchors.horizontalCenter: parent.horizontalCenter

    }

    Text{

        id: lab

        font: LVFont.ButtonRegular11

        color: LVColor.Text_Secondary

        lineHeight: 15

        width: 300

        lineHeightMode: Text.FixedHeight

        wrapMode: Text.WordWrap

        anchors.horizontalCenter: parent.horizontalCenter

        horizontalAlignment: Qt.AlignHCenter

    }

}
