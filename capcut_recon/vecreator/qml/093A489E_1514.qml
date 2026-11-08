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

import GeneralBizUI



Loader{

    id: root

    property string sourceImage: ""

    property real ratio: -1

    property bool isOfficalModel: false

    active: viewModel.isShowPreviewModel

    visible: active

    z: 10000

    

    Component {

        id: imageComponent

        Image{

            source: root.sourceImage

            anchors.fill: parent



            layer.enabled: true

            layer.effect: OpacityMask {

                maskSource: Rectangle{

                    width: root.width

                    height: root.height

                    radius: 6

                }

            }

        }

    }

    

    Component {

        id: imagePainterComponent

        ImagePainter{

            mediaSource: root.sourceImage

            anchors.fill: parent

            radius: 6

            autoSize: true

            mediaType: ImagePainter.ImageMedia

            useThumbCache: true

        }

    }

    

    sourceComponent: Rectangle{

        radius: 12

        color: LVColor.Fill_Background_Level3

        Loader{

            anchors.fill: parent

            anchors.margins: 12

            sourceComponent: root.isOfficalModel ? imageComponent : imagePainterComponent

        }

    }

}
