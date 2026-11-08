import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel

import TimeLine



import VECreator



TimelineSegment {

    id: root



    viewModel: TemplatePublishTimelineSegmentTextViewModel{}



    border.color: LVColor.White0

    border.width: viewModel.selected ? 1 : 0

    segmentAreaHoverEnabled: false

    isMenuEnabled: false



    contentView: Item {

        id: contentItem

        anchors.fill: parent

                

        Rectangle {

            id: background

            anchors.fill: parent

            color: LVColor.Track_Brown

            clip: true

            radius: 4

            MouseArea {

                anchors.fill: parent

                propagateComposedEvents: true

                onClicked: (mouse) => {

                    viewModel.onSegmentClicked(mouse.modifiers & Qt.ControlModifier);

                }

            }

            Image {

                id: lockImg

                z: 1

                source: viewModel.replaceEnabled ? "qrc:/TimeLine/resources/segment/unlocked.svg"

                                                 : "qrc:/TimeLine/resources/segment/locked.svg"

                sourceSize: Qt.size(24, 24)

                width: 24

                x: viewModel.lockPosX - viewModel.x

                anchors.verticalCenter: parent.verticalCenter

                MouseArea {

                    anchors.fill: parent

                    propagateComposedEvents: true

                    onClicked: {

                        viewModel.updateReplaceEnabled(!viewModel.replaceEnabled)

                    }

                }

                LVToolTip {

                    anchors.fill: parent

                    text: viewModel.replaceEnabled ? i18n.tr(CAPCUT ? "pc_template_material_support_replacement" : "pc_material_can_replace") : i18n.tr(CAPCUT ? "pc_template_material_not_replace" : "pc_material_cant_change")

                }

            }

            Text {

                id: segmentTextLabel

                anchors {

                    verticalCenter: parent.verticalCenter

                    left: parent.left

                    leftMargin: 32

                }

                font: LVFont.OverlineRegular10

                color: LVColor.White0_Text_Primary

                maximumLineCount: 1

                text: viewModel.contentText

                textFormat: Text.PlainText

            }

        }

        // Fragment lock mask layer

        Rectangle {

            anchors.fill: parent

            visible: viewModel && !viewModel.replaceEnabled

            color: LVColor.Black00

            opacity: 0.6

            z: 1000

            radius: 4

        }

        

        Component.onCompleted: {

            //viewModel.initView(root, frameContent);

            viewModel.componentCompleted();

        }

    }

}


