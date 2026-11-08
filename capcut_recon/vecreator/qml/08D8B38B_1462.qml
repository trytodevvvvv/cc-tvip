import FusionUI

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts



import GeneralBiz

import VECreator

import GeneralBizUI

import GeneralBiz

import Player

PanelSettingsGroup {

    id: root



    property VideoOutPaintingViewModel viewModel: VideoOutPaintingViewModel{}

    property bool fromCrop: true



    title: i18n.tr("pc_outpainting_ai_expansion")

    dataHeight: expandComponentLoader.implicitHeight

    width: parent.width

    useKeyFrame: false

    alignKeyFrame: false

    resetTip: i18n.tr("pc_outpainting_reset")

    useReset: viewModel.outpaintingPath

    useSummary: true

    summary: viewModel.summary

    checked: viewModel.checked

    collapsed: checked? false:true

    isMix:   viewModel.isMix

    visible: viewModel.isVisible

    limitSummaryWidth: CAPCUT

    vipIdentifier: viewModel.vipIdentifier

    onCheckBtnClicked: {

        viewModel.clickEnable(!root.checked)

    }

    onResetBtnClicked: { 

        if(viewModel.confirmReset()){

            viewModel.clickReset()

            if (expandComponentLoader.item) {

                expandComponentLoader.item.reset()

                expandComponentLoader.item.resetRatio()

            }

        }

    }



    expandComponent: VideoOutPaintingView {

        enabled: root.checked

        viewModel: root.viewModel

        fromCrop: root.fromCrop

    }

}


