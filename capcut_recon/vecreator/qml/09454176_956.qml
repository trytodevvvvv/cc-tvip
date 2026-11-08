import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import AIWriter

Flow {

    id: root

    property PromptInputViewModel inputViewModel: null

    property PromptSelectorListModel selectorListModel: null

    property string currentSelectedTabKey: selectorListModel ? selectorListModel.currentSelectedTabKey : ""



    spacing: 8



    signal sigClickTabKey(var tabKey)





    Repeater {

        id: flowRepeater

        model: selectorListModel

        delegate: AiWriterToolComponets.AiWriterTab {

            text: model.name

            checked: root.currentSelectedTabKey === model.tabKey

            onClicked: {

                root.sigClickTabKey(model.tabKey)

                inputViewModel?.trackAiWriterCategoryEvent(model.mode)

            }

        }

    }

}


