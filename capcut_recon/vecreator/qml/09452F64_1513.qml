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

Item{

    id: root

    property PromptInputViewModel viewModel: null

    property PromptSelectorListModel selectListModel: viewModel ? viewModel.selectorListModel : null

    property int rowCount: selectListModel ? selectListModel.curPageInputCount : 0

    property int bottomPadding: 16

    height: inputPageLayout.height



    ColumnLayout {

        id: inputPageLayout

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.leftMargin: 12

        anchors.rightMargin: 12

        spacing: 0

        height: implicitHeight



        Item {

            id: inputView

            Layout.fillWidth: true

            Layout.preferredHeight: height



            Component.onCompleted: {

                selectListModel?.setInputAreaView(inputView)

            }

        }



        PromptSelecterView {

            id: selectorView

            inputViewModel: viewModel

            selectorListModel: viewModel ? viewModel.selectorListModel : null

            Layout.topMargin: 12

            Layout.fillWidth: true



            onSigClickTabKey: function(tabKey){

                selectListModel?.updateTab(tabKey)

            }

        }



        Item {

            Layout.preferredHeight: 16

        }

    }

}


