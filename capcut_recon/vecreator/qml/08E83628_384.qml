uimport QtQuick

import QtQuick.Controls

import Agent



TextEdit {

    id: root

    

    property var model: MarkdownTextModel {

        Component.onCompleted: {

            model.quickTextDocument = Qt.binding(() => root.textDocument)

        }

    }

    

    textFormat: TextEdit.MarkdownText



    onLinkHovered: {}



    onLinkActivated: function(link) {

        // 
