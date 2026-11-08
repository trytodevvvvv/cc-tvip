import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import FunctionPanel

import VECreator



import GeneralBizUI

VEFlickable {

    id: root



    property TCDraftInspectorTextHighlightViewModel baseViewModel: null



    property bool isTextTemplate: false



    clip: true

    flickableDirection: Flickable.VerticalFlick

    boundsBehavior: Flickable.StopAtBounds

    contentHeight: highlighEditList.height + highlighStyleUnbound.height + splitLine1.height + highlighEditColumn.height + 100



    // / Keyword selection box

    TCHighlightEdit {

        id: highlighEditList



        height: 260

        anchors.top: parent.top

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.rightMargin: 12



        baseViewModel: root.baseViewModel.handler()

    }



    // / Keyword style unbinding control

    TCUnboundComboBox {

        id: highlighStyleUnbound



        anchors.top: highlighEditList.bottom

        anchors.topMargin: 16

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.rightMargin: 12



        labelName: i18n.tr("pc_subtitle_template_text_keyword_unbundle")

        comboBoxTitle: i18n.tr("pc_text_template_unselected")



        viewModel: root.baseViewModel.keywordStyleViewModel().handler().keywordViewModel

    }



    // / Separator

    Rectangle {

        id: splitLine1



        height: 2

        anchors.top: highlighStyleUnbound.bottom

        anchors.topMargin: 16

        anchors.left: parent.left

        anchors.right: parent.right

        color: LVColor.Line_Level2

    }



    // / Keyword style

    TCTextStyleEditColumn {

        id: highlighEditColumn



        anchors.top: splitLine1.bottom

        anchors.topMargin: 16

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.rightMargin: 12



        viewModel: root.baseViewModel.keywordStyleViewModel().handler().keywordViewModel

        flowerViewModel: root.baseViewModel.keywordStyleViewModel().handler().flowerViewModel

    }

}


