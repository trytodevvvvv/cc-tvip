ximport QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FusionUI

import Agent



Item {

    id: root



    property QuickEditViewModel viewModel: null

    readonly property int currentMode: viewModel ? viewModel.currentMode : 0



    width: 110

    height: 28



    readonly property var modeList: [

        { value: QuickEditDef.AGENT, label: i18n.tr("pc_edit_agent_mode_agent") },

        { value: QuickEditDef.GEN_VIDEO, label: i18n.tr("pc_edit_agent_mode_gen_video") },

        { value: QuickEditDef.GEN_IMAGE, label: i18n.tr("pc_edit_agent_mode_gen_image") }

    ]



    function modeLabel(value) {

        for (var i = 0; i < modeList.length; ++i) {

            if (modeList[i].value === value) return modeList[i].label

        }

        return ""

    }



    Rectangle {

        anchors.fill: parent

        radius: 6

        color: mouseArea.containsMouse ? LVColor.Alpha8W_White_008 : LVColor.Black1_BG_Level3



        RowLayout {

            anchors.fill: parent

            anchors.leftMargin: 8

            anchors.rightMargin: 6

            spacing: 4



            Text {

                Layout.fillWidth: true

                text: root.modeLabel(root.currentMode)

                color: LVColor.White0_Text_Primary

                font: LVFont.RegularRegular12

                elide: Text.ElideRight

            }



            Image {

                Layout.preferredWidth: 12

                Layout.preferredHeight: 12

                source: "qrc:/Agent/resources/chevron_down.svg"

                sourceSize.width: 24

                sourceSize.height: 24

            }

        }



        MouseArea {

            id: mouseArea

            anchors.fill: parent

            hoverEnabled: true

            onClicked: menu.popup(0, parent.height + 4)

        }



        Menu {

            id: menu

            Repeater {

                model: root.modeList

                MenuItem {

                    text: modelData.label

                    onTriggered: if (root.viewModel) root.viewModel.switchMode(modelData.value)

                }

            }

        }

    }

}


