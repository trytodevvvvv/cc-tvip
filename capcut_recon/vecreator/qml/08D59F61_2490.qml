import FusionUI

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts



import VECreator

import GeneralBizUI

PanelSettingsGroup {

    id: root

    readonly property real itemMargin: 12

    readonly property real margin: 12

    readonly property real rowSpacing: 16

    readonly property real rowHeight: 22

    readonly property real valueLeftMargin: CAPCUT ? 68 : 56

    required property VideoBasicSettingViewModel viewModel      //TODO



    title: i18n.tr("hierarchy")

    dataHeight: layerContainer.height

    useKeyFrame: false

    useReset: false

    useCheck: false

    visible: !viewModel.isRenderIndexTrackModeOn && !viewModel.isMultiSelect && !viewModel.isAllInMainTrack

    collapsible: false



    Connections {

        target: viewModel

        function onCurrentRenderIndexChanged() {

            layerView.currentIndex = viewModel.currentRenderIndex

        }

    }

    Item {

        id: layerContainer

        height: layerView.height

        width: parent.width

        y: parent.dataY

        clip: true



        VEGridView {

            id: layerView

            width: parent.width

            height: contentHeight

            anchors.left: parent.left

            anchors.top: parent.top



            cellHeight: 78

            cellWidth: 78



            model: viewModel.layerNumber



            interactive: !vePlatform.isOSX()



            delegate: Rectangle {

                id: wrapper



                enabled: viewModel.inCurrentSegmentTime

                width: 62

                height: 62

                radius: 8

                color: enabled ? LVColor.Black0 : LVColor.Black4

                border {

                    width: (layerView.currentIndex === index) ? 1.5 : 0

                    color: LVColor.Brand_Primary_Default

                }



                Text {

                    text: index + 1

                    color: enabled ? LVColor.Text_Primary : LVColor.Indigo0

                    font: LVFont.H4Headline20

                    anchors.centerIn: parent

                }



                MouseArea {

                    anchors.fill: parent

                    onClicked: {

                        layerView.currentIndex = index

                        viewModel.currentRenderIndex = index

                    }

                }

            }

        }

    }

}


