Ximport FusionUI

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import MaterialPanel



import GeneralBiz

import VECreator

import GeneralBizUI

import Player

import account_service

// enter



VEFlickable {

    id: root

    

    anchors.left: parent.left

    anchors.right: parent.right

    anchors.leftMargin: 10

    anchors.rightMargin: 10

    width: parent.width

    contentHeight: textArea.height

    clip: true

    flickableDirection: Flickable.VerticalFlick



    required property var placeholderText

    required property var maxChars

    required property var viewModel

    property alias lineCount: textArea.lineCount

    property string prompt: viewModel.prompt



    property AIGenerateTextEditorHelper helper: AIGenerateTextEditorHelper{}



    Component.onCompleted: {

        helper.setTextEdit(textArea)

        helper.setFixedLineHeight(17)

    }



    TextArea.flickable: TextArea {

        id: textArea

        text: root.prompt

        // placeholderText: root.placeholderText

        placeholderTextColor: LVColor.Text_Disabled

        height: contentHeight

        textFormat: Qt.PlainText

        padding: 0

        wrapMode: Text.Wrap

        color: LVColor.Text_Primary

        font: LVFont.SubtitleRegular12

        readOnly: false

        selectByMouse: true

        persistentSelection: true

        selectedTextColor: LVColor.Indigo0

        selectionColor: LVColor.White0_Text_Primary



        // 
