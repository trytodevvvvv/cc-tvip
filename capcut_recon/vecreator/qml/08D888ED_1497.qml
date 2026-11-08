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



    property NewVideoOutPaintingViewModel viewModel: NewVideoOutPaintingViewModel{}



    title: i18n.tr("pc_outpainting_ai_expansion")

    dataHeight: expandComponentLoader.implicitHeight

    width: parent.width

    useKeyFrame: false

    alignKeyFrame: false

    resetTip: i18n.tr("pc_outpainting_reset")

    useReset: true

    useSummary: viewModel.showSummary

    summary: i18n.tr("pc_expand_video_expanding_progress").arg(viewModel.progress)

    checked: viewModel.checked

    collapsed: checked? false:true

    isMix: false

    limitSummaryWidth: CAPCUT

    vipIdentifier: viewModel.vipIdentifier

    onCheckBtnClicked: {

        let needConfirm = root.checked && viewModel.page != 0

        if(needConfirm) {

            viewModel.confirmCancel(!root.checked)

        }

        else {

            viewModel.clickEnable(!root.checked)

        }

    }

    onResetBtnClicked: { 

        if(viewModel.confirmReset()){

            viewModel.clickReset()

        }

    }



    expandComponent: NewVideoOutPaintingView{

        enabled: root.checked

        viewModel: root.viewModel



        onHeightChanged: {

            root.dataHeight = height

        }

    }

}


