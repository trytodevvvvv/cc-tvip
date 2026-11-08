Pimport QtQuick

import QtQuick.Controls

import Agent

import FusionUI

import QtQuick.Shapes

import GeneralBizUI



ChatBaseMessage {

    id: root



    summaryContentItem: messageBubble

    property AgentChatMessageTextModel itemModel: null

    readonly property var quickEditContext: (typeof agentContext !== "undefined" && agentContext)

                                           ? agentContext.quickEdit : null

    isFromAgent: itemModel ? itemModel.isFromAgent : false

    isVisibleForFlash: itemModel ? itemModel.isVisibleForFlash : false

    // AB 
