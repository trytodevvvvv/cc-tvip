import FusionUI

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import VECreator

import GeneralBiz

import GeneralBizUI

import MaterialPanel



import Player

import VipBiz



PanelSettingsGroup {

    id: root



    property AIImageInterpretationGroupViewModel viewModel : AIImageInterpretationGroupViewModel{

        Component.onCompleted: {

            viewModel.setScene("function_panel")

        }

    }

    property bool isRunning: viewModel.isRunning || viewModel.preparing

    readonly property real itemMargin: 12

    readonly property real margin: 12

    readonly property real rowSpacing: 16

    readonly property real rowHeight: 22

    readonly property real valueLeftMargin: CAPCUT ? 68 : 56



	title: i18n.tr("pc_photoacting_name")

    width: parent.width

    useReset: viewModel.success

    useKeyFrame: false

    alignKeyFrame: false

    vipIdentifier: vip.ImageInterpretation

	dataHeight: expandComponentLoader.implicitHeight

    opacity: enabled ? 1 : 0.6

    useSummary: true

    summary: viewModel.progressInfo

	checked: viewModel.entranceChecked

	isMix: false

    visible: viewModel.entranceVisible

    limitSummaryWidth: CAPCUT

    resetTip: i18n.tr("pc_lipsync_button_clear")



    property bool realVisible: visible && parent.visible



    onResetBtnClicked: {

		viewModel.onResetClick()

    }

    

	onCheckBtnClicked: {

		viewModel.onCheckedClick(!checked)

	}

    

    onCollapsedChanged: {

        if (!root.collapsed) {

            viewModel.trackVipFunctionDetails("show")

        }

    }

    

    onRealVisibleChanged: {

        if (realVisible) {

            viewModel.trackVipFunctionDetails("entrance_show")

            viewModel.trackPhotoActingInputPanel("show")

            if (!root.collapsed) {

                viewModel.trackVipFunctionDetails("show")

            }

        }

    }

    

	onVisibleChanged: {

	}



    signal closePopup

    function hideAllPopup() {

        root.closePopup()

    }



	IsInVisibleArea {

		id: judgeVisible

	}



	onParentChanged: {

		judgeVisible.isInVisibleArea(root, function() {

			// ViewModel generation in the visual area

			viewModel.initPresetToneViewModel()

		}, null)

	}



    expandComponent: Item {

        height: collapsible ? (aiImageInterpretationBaseView.height + aiImageInterpretationGenerateView.height + aiImageInterpretationGenerateView.anchors.topMargin) : 0

        AIImageInterpretationBaseView {

            id: aiImageInterpretationBaseView

	    	width: parent.width

            viewModel: root.viewModel

            showImageRect: false



            enabled: !root.isRunning && root.checked

            opacity: enabled ? 1 : 0.3

            panelName: "function_panel"

        }



        AIImageInterpretationGenerateView {

            id: aiImageInterpretationGenerateView

            panelName: "function_panel"

	    	width: parent.width

	    	anchors {

	    		top: aiImageInterpretationBaseView.bottom

                topMargin: 16

	    	}

            enabled: root.checked

            viewModel: root.viewModel

        }

    }

}


