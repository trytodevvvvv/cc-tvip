import FusionUI

import FunctionPanel

import MaterialPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts



import GeneralBiz

import VECreator

import GeneralBizUI

import Player

import account_service



Item {

    id: root

    required property AIImageInterpretationViewModel viewModel

    property bool isRunning: viewModel.isRunning || viewModel.preparing

    

    onVisibleChanged: {

        if (visible) {

            delayInit()

            viewModel.trackVipFunctionDetails("entrance_click")

            viewModel.trackVipFunctionDetails("entrance_show")

            viewModel.trackVipFunctionDetails("show")

            viewModel.trackPhotoActingInputPanel("show")

        }

    }

    

    function delayInit() {

        viewModel.doInit()

        delayInitPresetToneViewModelTimer.running = true

    }

    

    Timer {

        id: delayInitPresetToneViewModelTimer

        interval: 100

        repeat: false

        onTriggered: {

            viewModel.initPresetToneViewModel()

        }

    }

    

    VEFlickable {

        id:contentItem

        clip: true

        contentWidth: width

		contentHeight: aiImageInterpretationBaseView.height + aiImageInterpretationBaseView.anchors.topMargin*2

        anchors {

            top:parent.top

            bottom:bottomRect.top

            left: parent.left

            right: parent.right

        }

        

        AIImageInterpretationBaseView {

            id: aiImageInterpretationBaseView

			anchors {

				top: parent.top

				topMargin: 12

				left: parent.left

				leftMargin: 12

				right: parent.right

				rightMargin: 12

			}

            viewModel: root.viewModel

            showImageRect: true

            panelName: "material_panel"

            

			enabled: !root.viewModel.preparing

			opacity: enabled ? 1 : 0.3

            

            onContentYNeedChanged:(y)=> {

                if (contentItem.height < y) {

                    contentItem.contentY = (y - contentItem.height) + bottomRect.height

                }

            }

        }

	}

    

    QUIShapeRectangle {

        id: bottomRect

        height: generateBtn.height + 16

        color: LVColor.Fill_Background_Level4

        rightBottomRadius: 8

        clip: true

        anchors {

            bottom: parent.bottom

            left: parent.left

            right: parent.right

        }



		AIImageInterpretationGenerateView {

            id: generateBtn

			anchors {

				verticalCenter: parent.verticalCenter

                left: parent.left

                right: parent.right

			}

			viewModel: root.viewModel

		}

    }

}


