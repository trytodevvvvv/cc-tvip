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

import VipBiz



// Points bar

Item {

    // Points bar background

    property alias amount: creditBar.amount

    Rectangle {

        anchors.fill: parent

        color: LVColor.Black3_BG_Level4

        visible: creditBar.visible

    }



    VipFeatureCreditBar {

        id: creditBar

        visible: true

        anchors.verticalCenter: parent.verticalCenter

        anchors.horizontalCenter: parent.horizontalCenter

        width: parent.width - 24

        height: 20

        identifier: vip.ai_sound

    }





    Rectangle {

        anchors.bottom: parent.bottom

        color: LVColor.Alpha30B_Black_035

        visible: creditBar.visible

        height: 1

        width: parent.width

    }

}
