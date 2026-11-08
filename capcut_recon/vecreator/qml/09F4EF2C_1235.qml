import QtQuick

import QtQuick.Controls

import QtQuick.Window

import Qt5Compat.GraphicalEffects



import FusionUI

import VipBiz



import VECreator

Item {

    id: root

    property VipFeatureIconViewModel iconViewModel: null

    // Whether to enable mouseArea click event

    property bool enableClick: false

    property bool enabled: true



    width: iconViewModel.iconSize.width

    height: iconViewModel.iconSize.height



    function click() {

    }



    Image {

        id: vipLogo

        anchors.fill: parent

        source: iconViewModel.iconSource

        sourceSize: iconViewModel.iconSourceSize

        fillMode: Image.PreserveAspectFit

        asynchronous: true

    }

   

   Rectangle {

       id: mask

       anchors.fill: parent

       color: LVColor.Black00

       opacity: 0.6

       visible: !root.enabled

       layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? mask.visible : true

       layer.effect: OpacityMask {

           maskSource: vipLogo

       }

   }

   

    MouseArea {

        anchors.fill: parent

        enabled: enableClick

        cursorShape: Qt.PointingHandCursor

        onClicked: {

            root.click()

        }

    }

}


