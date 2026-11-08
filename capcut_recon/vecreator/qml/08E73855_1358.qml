qimport QtQuick

import QtQuick.Controls

import Agent

import FusionUI

import GeneralBizUI



ChatBaseMessage {

    id: root

    property AgentChatMessageFailedModel itemModel: null

    readonly property bool canRetry: itemModel ? itemModel.canRetry : true

    readonly property real retryReservedWidth: canRetry ? retryItem.width + 12 : 0

    isVisibleForFlash: itemModel ? itemModel.isVisibleForFlash : false



    Rectangle {

        width: Math.min(root.maxChatWidth, messageText.implicitWidth + 24 + root.retryReservedWidth)

        height: messageText.height + 24

        color: LVColor.Alpha4W_White_004

        border.width: 0.5

        border.color: "#1F073247"

        radius: 10



        TextEdit {

            id: messageText

            color: LVColor.Text_Secondary

            font: LVFont.AgentTextRegular

            text: itemModel ? itemModel.text : ""

            wrapMode: TextEdit.Wrap

            width: Math.min(Math.max(root.maxChatWidth - 24 - root.retryReservedWidth, 0), implicitWidth)

            height: Math.max(contentHeight - 6, 0)

            anchors.verticalCenter: parent.verticalCenter

            anchors.left: parent.left

            anchors.leftMargin: 12

            lineHeightMode: Text.ProportionalHeight

            lineHeight: 1.4

            readOnly: true

            // Mobile Qt 
