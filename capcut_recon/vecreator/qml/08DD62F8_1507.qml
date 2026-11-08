import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import FunctionPanel



import VECreator

import GeneralBizUI

Item {

    id: root

    property MultiSelectEditSettingViewModel viewModel: MultiSelectEditSettingViewModel{}

    property real margin: 12

    property real rowSpacing: 16

    property real rowHeight: 22

    property color headerTextColor : LVColor.Text_Primary

    readonly property real valueLeftMargin: CAPCUT ? 68 : 56



    height: 315



    anchors.fill: parent



    Rectangle {

        height: 1

        width: parent.width

        color: LVColor.Black3

        anchors {

            top: parent.top

            left: parent.left

            leftMargin: margin

            right: parent.right

            rightMargin: margin

        }

    }



    Column {

        id: basicColumn

        spacing: root.rowSpacing

        topPadding: root.rowSpacing

        bottomPadding: root.rowSpacing

        width: parent.width

        anchors {

            top: parent.top

            left: parent.left

            leftMargin: margin

            right: parent.right

            rightMargin: margin

        }



        // Base

        SegmentTransformView {

            id: transformGroup

            keyframeMgr: null

            Component.onCompleted: {

                root.viewModel.registerSegmentTransformViewModel(transformGroup.viewModel)

            }

        }

    }



}


