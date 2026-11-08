import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import Qt5Compat.GraphicalEffects

import FusionUI

import GeneralBiz 



import VECreator

Item {

    id: root

    anchors.fill: parent



    property MaskLayerUtilsView maskLayerView 

    property url contentItemSource



    Rectangle {

        id: maskRect



        anchors.fill: parent

        color: LVColor.Black00

        layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? visible : true



        visible: false

    }



    Rectangle {

        id: highlightRect



        anchors.fill: parent

        color: LVColor.Clear

        visible: false



        Repeater {

            model: maskLayerView.highlightItemsRect



            Rectangle {

                property var r: JSON.parse(modelData)



                height: r.height

                radius: r.radius

                width: r.width

                x: r.x

                y: r.y

            }

        }

    }

    OpacityMask {

        anchors.fill: maskRect

        invert: true

        maskSource: highlightRect

        opacity: 0.6

        source: maskRect

    }



    Loader {

        id: contentItemLoader

        anchors.fill: parent

        source: contentItemSource

    }

}
