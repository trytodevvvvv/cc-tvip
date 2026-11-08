$import QtQuick

import GeneralBizUI

import FusionUI

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import VipBiz



Item {

    id: root

    property string btnText: ""

    property string btnTextColor: ""

    property string btnBgColor: ""

    property string btnBgImg: ""

    property int btnRadius: 6

    property int btnTextWidth: btnText.implicitWidth

    property alias enabled: btn.enabled

    property alias btnFont: btnText.font



    AbstractButton {

        id: btn

        anchors.fill: parent



        VimoColorBgRect {

            id: bgRect

            anchors.fill: parent

            radius: root.btnRadius

            bgColor: root.btnBgColor

        }



        // 
