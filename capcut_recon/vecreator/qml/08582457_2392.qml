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

// enter



VEFlickable {

    id: root

    

    anchors.leftMargin: 2

    anchors.rightMargin: 2

    anchors.left: parent.left

    anchors.right: parent.right

    contentHeight: textArea.height

    clip: true

    flickableDirection: Flickable.VerticalFlick

    verticalScrollbar.visible: false



    required property var viewModel

    property bool useReferencePlaceholder: false

    property string placeholderText: ""

    property alias lineCount: textArea.lineCount

    property alias placeholderTextOpacity: placeholderText.opacity

    

    property alias cursorPos: textArea.cursorPosition



    property AIGenerateTextEditorHelper helper: AIGenerateTextEditorHelper{}

    signal mentionRequested()



    function insertMention(name) {

        textArea.insert(textArea.cursorPosition, name + " ")

        root.focusTextArea()

    }



    Component.onCompleted: {

        helper.setTextEdit(textArea)

        root.focusTextArea()

    }



    function focusTextArea(){

        textArea.forceActiveFocus(Qt.MouseFocusReason)

        textArea.focus = true

    }



    TextArea.flickable: TextArea {

        id: textArea

        placeholderTextColor: LVColor.Text_Disabled

        height: contentHeight

        padding: 0

        wrapMode: Text.Wrap

        color: LVColor.Text_Primary

        font: LVFont.SubtitleRegular12

        readOnly: false

        selectByMouse: true

        persistentSelection: true

        selectedTextColor: LVColor.Indigo0

        selectionColor: LVColor.White0_Text_Primary

        text: viewModel.prompt



        MouseArea {

            id: textAreaMouseArea

            anchors.fill: parent

            hoverEnabled: true

            propagateComposedEvents: true

            onPressed: {

                viewModel.reportPanelAction("click_input")

                if(!textArea.focus) {

                    root.focusTextArea()

                }

                mouse.accepted = false

            }

            onReleased: mouse.accepted = false

            onClicked: mouse.accepted = false

        }



        // 
