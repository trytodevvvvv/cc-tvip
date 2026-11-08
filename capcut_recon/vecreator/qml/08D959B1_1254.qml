import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FusionUI

import FeedFlow

import FunctionPanel

import VECreator



import GeneralBizUI

Item {

    id: root

    readonly property real rowHeight: 22

    readonly property real rowSpacing: 16

    readonly property var settingGroupNameAnimationSetting: i18n.tr("pc_subtitle_template_animation_tab_setting")

    property var animationViewModel: null



    property var contentHeight: row.height + root.rowSpacing + line.contentHeight

    property var resetTarget: line.resetTarget

    anchors.fill: parent



    Row {

        id: row

        anchors {

            left: parent.left

            right: parent.right

            top: parent.top

        }

        height: 30

        spacing: 8



        TCDraftInspectorCaptionButton {

            title: root.settingGroupNameAnimationSetting

            selected: true

        }

    }



    TCDraftInspectorCaptionLine {

        id: line

        anchors {

            left: parent.left

            right: parent.right

            top: row.bottom

            topMargin: root.rowSpacing

            bottom: parent.bottom

        }

        viewModel: root.animationViewModel

    }

}


