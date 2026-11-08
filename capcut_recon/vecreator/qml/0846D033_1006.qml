import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import Player

import GeneralBizUI

ReferenceLineCanvas {

    id: root

    viewModel: ReferenceLinesViewModel{

        realCanvasRect: root.realCanvasRect

        Component.onCompleted: root.initSlots();

    }

    visible: viewModel.referenceLineVisible



    Component.onCompleted: {

       root.viewModel.componentCompleted()

    }



    ToolTip {

        x: root.mousePos.x - width / 2

        y: root.mousePos.y + 20

        background: Rectangle {

            anchors.fill: parent

            color: Qt.rgba(0,0,0,0.6)

            radius: 4

        }

        contentItem: Text {

            text: viewModel.positionTip

            font: LVFont.OverlineRegularCom10

            color: LVColor.Text_Tertiary

        }

        visible: root.showTip && !root.viewModel.editWindowVisible && !root.menuVisible && root.hoverMoving

    }

}


