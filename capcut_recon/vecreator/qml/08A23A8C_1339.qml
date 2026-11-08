:import QtQuick

import QtQuick.Window

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import VECreator

import GeneralBizUI



Flow {

    id: root

    property int currentIndex: 0

    signal tabClicked(int index)

    height: 24

    spacing: 8



    Repeater {

        model: ["pc_add_audio_tab_all" , "pc_add_audio_tab_sound_effects", "pc_add_audio_tab_music", "pc_add_audio_tab_recording"]



        Rectangle {

            radius: 4

            height: 24

            width: content.contentWidth + 16



            color: selected ? Qt.rgba(0, 193, 205, 0.12) : Qt.rgba(255, 255, 255, 0.08)



            property bool selected: model.index == root.currentIndex

            Text{

                id: content

                anchors.centerIn: parent

                text: i18n.tr(modelData)

                color: selected ? LVColor.Brand_Primary_Default : LVColor.Text_Secondary

                font: LVFont.SubtitleMedium12

            }

            MouseArea {

                anchors.fill: parent

                cursorShape: Qt.PointingHandCursor

                onClicked: {

                    root.currentIndex = model.index

                    root.tabClicked(model.index)

                }

            }

        }

    }

}


