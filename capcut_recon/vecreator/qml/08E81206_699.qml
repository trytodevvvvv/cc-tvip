import QtQuick

import QtQuick.Layouts

import FusionUI

import Agent



Item {

    id: root



    property QuickEditViewModel viewModel: null



    visible: viewModel && viewModel.currentMode === QuickEditDef.GEN_VIDEO

    height: visible ? content.implicitHeight + 8 : 0



    Behavior on height { NumberAnimation { duration: 120 } }



    RowLayout {

        id: content

        anchors.fill: parent

        anchors.topMargin: 4

        spacing: 8



        Text {

            text: i18n.tr("pc_edit_agent_gen_video_params_placeholder")

            color: LVColor.Alpha40W_White_04

            font: LVFont.RegularRegular12

            Layout.fillWidth: true

        }

    }

}


