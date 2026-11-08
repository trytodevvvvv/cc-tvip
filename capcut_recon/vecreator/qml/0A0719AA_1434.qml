import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI

import VECreator



import FeedFlow

import GeneralBizUI

import MaterialPanel

Rectangle {

    id: playerMask

    anchors.fill: parent

    color: LVColor.Black1

    

    property int topRadius: FeedFlowUtils.templateArchOptEnabled ? 8 : 8

    property int bottomRadius: FeedFlowUtils.templateArchOptEnabled ? 0 : 8



    layer.enabled: true

    layer.effect: OpacityMask {

        maskSource: Item {

            // There is an exception directly using QUIShapeRectangle, and then split it into two Rectangles to implement it.

            width: playerMask.width

            height: playerMask.height

            Rectangle {

                anchors {

                    left: parent.left

                    right: parent.right

                    top: parent.top

                    bottom: parent.bottom

                    bottomMargin: 16

                }

                radius: playerMask.topRadius

            }

            Rectangle {

                anchors {

                    left: parent.left

                    right: parent.right

                    top: parent.top

                    topMargin: 16

                    bottom: parent.bottom

                }

                radius: playerMask.bottomRadius

            }

        }

        invert: true

    }

}


