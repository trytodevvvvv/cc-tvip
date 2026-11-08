import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI



AbstractButton {

    id: root



    property string arrowIconUrl: ""

    property var gradient: Gradient {

        GradientStop {

            color: "#6B67FF"

            position: 0.1515

        }

        GradientStop {

            color: "#3F62FF"

            position: 0.5006

        }

        GradientStop {

            color: "#1598E1"

            position: 0.8462

        }

    }



    hoverEnabled: true

    implicitHeight: 24



    background: Item {

        Item {

            id: bgColor



            anchors.fill: parent

            visible: false



            LinearGradient {

                id: gradientItem



                anchors.fill: parent

                end: Qt.point(height / Math.tan(20 * Math.PI / 180), height)

                gradient: root.gradient

                start: Qt.point(0, 0)

            }

            // Disable darkening

            Rectangle {

                anchors.fill: parent

                color: "black"

                opacity: root.enabled ? 0 : 0.6

            }

            // Press to darken

            Rectangle {

                anchors.fill: parent

                color: "black"

                opacity: (root.enabled && root.pressed) ? 0.2 : 0

            }

        }

        Rectangle {

            id: maskRect



            anchors.fill: parent

            radius: 4

            visible: false

        }

        OpacityMask {

            anchors.fill: bgColor

            maskSource: maskRect

            source: bgColor

        }

    }

    contentItem: Item {

        implicitWidth: contentRow.width + 16

        // In order to solve the problem of disable black mask edge penetration, the black mask is placed in OpacityMask, so the text is no longer full of black masks.

        opacity: root.enabled ? 1 : 0.2



        Row {

            id: contentRow



            anchors.centerIn: parent

            spacing: 4



            LVSVGImage {

                anchors.verticalCenter: parent.verticalCenter

                height: root.icon.height

                source: root.icon.source

                width: root.icon.width

            }

            Text {

                anchors.verticalCenter: parent.verticalCenter

                color: LVColor.White0

                font: LVFont.ButtonSemibold11

                text: root.text

            }

            LVSVGImage {

                anchors.verticalCenter: parent.verticalCenter

                source: root.arrowIconUrl

                visible: root.arrowIconUrl.length > 0

            }

        }

    }

}


