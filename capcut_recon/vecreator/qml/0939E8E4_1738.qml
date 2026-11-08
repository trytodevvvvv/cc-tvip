import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import FusionUI

import HomeScene

import VECreator

import MaterialPanel

import AIModel

import GeneralBiz



Flow{

    id: flow

    property alias model: rp.model

    anchors{

        left: parent.left

        right: parent.right

    }

    spacing: 12

    Repeater{

        id: rp

        delegate: Image{

            id: previewImage

            width: iconWidth

            height: iconHeight

            source: modelData.path

            sourceSize: AppPerformanceGlobalConfig.qmlImageSourceSizeEnable

                        ? AppPerformanceGlobalConfig.imageSourceSizeForItem(this, source, width, height)

                        : undefined

            fillMode: Image.Stretch

            cache: true

            asynchronous: true

            layer.enabled: true

            layer.effect: OpacityMask {

                maskSource: Rectangle{

                    width: previewImage.width

                    height: previewImage.height

                    radius: 8

                }

            }



            Image{

                id: validIcon

                anchors.right: parent.right

                anchors.top: parent.top

                anchors.topMargin: 5

                anchors.rightMargin: 3.75

                source: modelData.valid ? "qrc:/AIModel/resources/ai_model_valid.svg" : "qrc:/AIModel/resources/ai_model_invalid.svg"

                sourceSize: Qt.size(16, 16)

                width: 16

                height: 16

                visible: previewImage.status === Image.Ready

            }

        }

    }

}


