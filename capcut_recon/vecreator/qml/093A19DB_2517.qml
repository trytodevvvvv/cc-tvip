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



Rectangle{

    id: root

    width: 360

    height: smartImage.height + contentColumn.height + 40

    anchors.centerIn: parent



    color: LVColor.Black1_BG_Level3



    radius: 8



    Image{

        id: closeBtn

        width: 24

        height: 24

        anchors.right: parent.right

        anchors.top: parent.top

        anchors.rightMargin: 16

        anchors.topMargin: 16

        sourceSize: Qt.size(24, 24)

        z: 1000

        source: "qrc:/AIModel/resources/close_overlay.svg"

        MouseArea{

            anchors.fill: parent

            cursorShape: Qt.PointingHandCursor

            onClicked: {

                viewModel.setWelcomeItemShown()

            }

        }

    }



    AnimatedImage {

        id: smartImage

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.top: parent.top

        height: 240

        cache: true

        asynchronous: true

        source: viewModel.welcomeItemVideo

        playing: root.visible && source != ""

        layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? root.visible : true

        layer.effect: OpacityMask {

            maskSource: Rectangle{

                width: smartImage.width

                height: smartImage.height

                radius: 6

            }

        }

    }



    Column{

        id: contentColumn

        anchors.top: smartImage.bottom

        anchors.topMargin: 20

        anchors.left: parent.left

        anchors.leftMargin: 20

        anchors.right: parent.right

        anchors.rightMargin: 20

        spacing: 8

        Text{

            text: i18n.tr("pc_fashionmodel_desc_title")

            font: LVFont.H5Headline16

            color: LVColor.Text_Primary

            anchors.left: parent.left

            anchors.right: parent.right

        }

        Text{

            text: i18n.tr("pc_fashionmodel_desc_detail")

            font: LVFont.SubtitleRegular14

            color: LVColor.Text_Tertiary

            wrapMode: Text.WordWrap

            anchors.left: parent.left

            anchors.right: parent.right

            lineHeight: 18

            lineHeightMode: Text.FixedHeight

        }

    }

}




