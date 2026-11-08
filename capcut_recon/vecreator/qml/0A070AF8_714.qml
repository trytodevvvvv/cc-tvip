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

    height: FeedFlowUtils.templateArchOptEnabled ? 32 : 55

    anchors {

        left: parent.left

        right: parent.right

        bottom: parent.bottom

    }

    gradient: Gradient {

        stops: [

            GradientStop {

                color: "#00000000"

                position: 0

            },

            GradientStop {

                color: FeedFlowUtils.templateArchOptEnabled ? "#40000000" : "#FF000000"

                position: 1

            }

        ]

    }

}


