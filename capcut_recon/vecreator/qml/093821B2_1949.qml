import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI



import QtQml

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import HomeScene

import GeneralBizUI

import SceneManager

import DigitalHuman

Item {

	id: root

	anchors {

		top: parent.top

		left: parent.left

		right: parent.right

	}

	

	property var toneCategoryViewModel: null

    property AiAvatarViewContext viewContext: root.toneCategoryViewModel? root.toneCategoryViewModel.viewContext : null

	property real contentDataHeight: (scriptSettingView.visible ? scriptSettingView.height : 0) +  toneCategoryView.height

	property bool toneCategoryPanelFold: toneCategoryView.visible && toneCategoryView.panelFold

	height: root.contentDataHeight

	function viewPortTopPositionChange(yPosition) {

        let viewPoint = root.mapToItem(toneCategoryView, Qt.point(0, yPosition))

        toneCategoryView.viewPortTopPositionChange(viewPoint.y);

    }



	// Text box

	MaterialPanelAiAvatarScriptSettingSubView {

		id: scriptSettingView

        anchors{

            top: parent.top

			topMargin: 12

            left: parent.left

            right: parent.right

        }

		visible: root.viewContext && root.viewContext.viewEntranceType === AiAvatarViewContext.ViewEntranceType.MaterialEntrance

        height: 120

        onLastTextValueChanged: {

            root.viewContext.inputText = scriptSettingView.lastTextValue

        }

        onClickTextField: {

            root.viewContext.onClickTextField()

        }

	}



	AiAvatarToneCategoryView {

		id: toneCategoryView

		anchors {

            top: scriptSettingView.visible? scriptSettingView.bottom : parent.top

            left: parent.left

            right: parent.right

        }



		categoryViewModel: root.toneCategoryViewModel

	}

}


