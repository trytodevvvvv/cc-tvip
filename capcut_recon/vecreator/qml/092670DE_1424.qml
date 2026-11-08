import QtQuick

import GeneralBiz

import FusionUI



import VECreator

import TextEditor

import GeneralBizUI

LVWindow {

    id: window



    property TextRoughEditorWindow viewModel: null

    property bool isConfirmButtonClicked: false

    property bool isOSX: vePlatform.isOSX()



    width: 540

    height: 400

    resizable: true

    movable:  true

    showCloseBtn: true

    showMaxBtn: false

    showMinBtn: false



    interceptClose: true

    onAttemptClose: {

        window.realClose()

        if(viewModel){

            viewModel.onClose()

        }

        

    }



    onActiveFocusItemChanged: {

        if(activeFocusItem == null){

            console.log("[text_editor]onActiveFocusItemChanged", false)

            viewModel.onActiveChanged(false)

        } else {

            console.log("[text_editor]onActiveFocusItemChanged", true)

            viewModel.onActiveChanged(true)

        }

    }

    

	onActiveChanged: {

        console.log("[text_editor]onActiveChanged active", active)

		//viewModel.onActiveChanged(active)

	}



    LVWindow.TitleBar {

        id: titleBar

        title: i18n.tr("pc_text_cut_transcript_based_editing")

    }



    TextRoughEditorView {

        anchors {

            top:parent.top

            topMargin: 36

            left: parent.left

            right: parent.right

            bottom: parent.bottom

        }

    }

}


