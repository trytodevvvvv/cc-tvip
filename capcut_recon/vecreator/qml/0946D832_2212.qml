import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import Qt5Compat.GraphicalEffects

import FusionUI

import VECreator

import ArticleVideo



AbstractButton {

    id: checkButton



    property  bool isDurationBtn: true

    checkable: true

    implicitHeight: 24



    background: Item {

        anchors.fill: parent



        Rectangle {

            anchors.fill: parent

            color: checkButton.checked && isDurationBtn ? LVColor.Clear : LVColor.White0A

            radius: 4

        }

        

        GradientItem {

            anchors.fill: parent

            visible: checkButton.checked && isDurationBtn



            linearGradient: LinearGradient {

                anchors.fill: parent

                start: Qt.point(0, 0)

                end: Qt.point(width, 0)

                gradient: Gradient {

                    GradientStop {

                        color: "#0497E1"

                        position: 0

                    }

                    GradientStop {

                        color: "#7357FF"

                        position: 1

                    }

                }

            }

            

            maskItem: Rectangle {

                anchors.fill: parent

                border.color: "white"

                color: "transparent"

                radius: 4

            }

        }

    }

    Image {

        id: iconImage

        sourceSize: Qt.size(12,12)

        width: 12

        height: 12

        visible: !isDurationBtn

        source: "qrc:/ArticleVideo/resources/aiarticle_aiwriter_selling_add.svg"

        asynchronous: true

        anchors{

            left: parent.left

            leftMargin: 8

            top: parent.top

            topMargin: 6

        }

    }

    // Add an icon to the prompt word to move out

    property  string textMoveRight: (isDurationBtn ? "" : "    ")



    contentItem: Item {

        implicitWidth: textItem.width + 24

        Text {

            id: textItem



            anchors.centerIn: parent

            color: LVColor.White0

            font: LVFont.ButtonSemibold11

            text:  textMoveRight + checkButton.text

        }

    }

}


