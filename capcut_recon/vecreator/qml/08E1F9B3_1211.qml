import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import FunctionPanel

import VECreator

import GeneralBizUI

import Qt5Compat.GraphicalEffects



Rectangle {

    id: soundWaveContent

    visible: true

    radius: 4

    color: LVColor.Track_Steel



    property SoundWaveRenderer waveItem: soundWaveItem

    property bool isChecking: true



    SoundWaveRenderer {

        id: soundWaveItem

        anchors.fill: parent

        radius: parent.radius

    }



    Item {

        id: scanItem

        clip: true

        anchors.fill: soundWaveItem

        Image {

            id: scanImage

            anchors {

                top: soundWaveItem.top

            }

            source: "qrc:/FunctionPanel/resources/function_assistant/AudioLoading.svg"

            visible: !isChecking

            fillMode: Image.PreserveAspectCrop

            height: soundWaveItem.height

            width: 244

            x: -100

            NumberAnimation on x {

                from: -100

                to: scanItem.width

                duration: 2000

                running: visible

                loops: Animation.Infinite

            }

        }

    }

}
