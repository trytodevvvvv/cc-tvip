rimport QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import FunctionPanel

import VECreator



import GeneralBizUI

// /Universal style unbinding control

// / This control serves the following functions:

// / 1. Subtitle template keyword style unbinding;

// / 2. Text template Replace multilingual style unbinding (delay processing);

Rectangle {

    id: root



    /// propertys from outside

    property string labelName: ""

    property string comboBoxTitle: ""

    property var viewModel: null



    /// readonly propertys

    readonly property real unboundLabelHeight: 22

    readonly property real unboundComboBoxHeight: 22

    readonly property real rowSpacing: 16



    color: LVColor.Fill_Background_Level3

    height: unboundLabelHeight + unboundComboBoxHeight + rowSpacing



    Connections {

        target: viewModel



        onUnboundStyleChanged: (ui_types) => {

            contentArea.refreshAllButtonUnCheckUI();



            var len = ui_types.length;

            for(let i = 0; i < len; i++) {

                contentArea.refreshButtonCheckUI(ui_types[i]);

            }

        }

    }



    function close() {

        unboundComboBox.closePopup();

    }



    /// Label

    Item {

        id: unboundLabel

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.top: parent.top

        height: root.unboundLabelHeight



        Text {

            id: unboundText

            anchors.left: parent.left

            width: parent.width

            color: LVColor.Grey5

            font: LVFont.ButtonRegular11

            elide: Text.ElideRight



            text: root.labelName



            LVToolTip {

                anchors.fill: parent

                visible: parent.truncated

                text: parent.text

            }

        }

    }



    /// ComboBox

    UnbindComboBox {

        id: unboundComboBox

        height: root.unboundComboBoxHeight

        width: parent.width

        anchors.top: unboundLabel.bottom

        anchors.topMargin: root.rowSpacing

        textColor: LVColor.White0

        textFont: LVFont.SubtitleRegular11

        backgroundColor: LVColor.Fill_Background_Level4

        defaultColor: LVColor.Fill_Button_Level2

        borderColor: LVColor.Fill_Button_Level2

        displayTextElideMode: Text.ElideRight

        title: !contentArea.checkedName ? root.comboBoxTitle : contentArea.checkedName

        contentViewHeight: 220

        contentView: TCUnboundPopup {

            id: contentArea

            color: LVColor.Clear



            onUnboundCheckButtonClicked: (unbound_type, check_state) => {

                if(viewModel) {

                   viewModel.updateUnboundStyle(unbound_type, check_state);

                }

            }

        }

    }

}


