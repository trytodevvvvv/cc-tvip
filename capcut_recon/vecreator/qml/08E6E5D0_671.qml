import QtQuick

import QtQuick.Controls

import Agent

import FusionUI

import QtQuick.Shapes

import GeneralBizUI



ChatBaseMessage {

    id: root

    summaryContentItem: messageBubble

    property AgentChatMessageMarkdownModel itemModel: null

    isFromAgent: itemModel ? itemModel.isFromAgent : false

    isVisibleForFlash: itemModel ? itemModel.isVisibleForFlash : false

    readonly property bool useLocalAgentStyle: root.localAgentUi && root.isFromAgent



    // Wrap the text + feedback row in a Column so they stack vertically.

    // Without this, both end up as siblings of contentHolder (a sizeless

    // Item), which paints them at the same origin 
