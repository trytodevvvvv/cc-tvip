	?import FusionUI

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts



import GeneralBiz

import VECreator

import GeneralBizUI

import Player

PanelSettingsGroup {

    id: root

    property bool repaintGroup : true

    property VideoInPaintingViewModel viewModel: VideoInPaintingViewModel{}

    title: repaintGroup ? i18n.tr("pc_inpainting_ai_redraw") : i18n.tr("pc_inpainting_ai_clear")

    dataHeight: expandComponentLoader.implicitHeight

    width: parent.width

    useKeyFrame: false

    alignKeyFrame: false

    useReset: !root.useSummary && viewModel.page != 1

    vipIdentifier: viewModel.vipIdentifier

    //vipFeature: viewModel.vipFeature

    //limitFreeFeature: !viewModel.vipFeature

    useSummary: viewModel.showSummary || viewModel.showSmartSelectSummary

    summary: viewModel.showSummary? i18n.tr("pc_inpainting_removing_progress").arg(viewModel.progress): i18n.tr("pc_replace_recognizing_progress").arg(viewModel.smartSelectProgress)

    checked: viewModel.checked

    collapsed: checked? false:true

    isMix: false

    visible: viewModel.visible

    limitSummaryWidth: CAPCUT



    onCheckBtnClicked: {

        let needConfirm = root.checked && 

            (viewModel.page == 1 || (viewModel.page == 2 && viewModel.state != 3) || viewModel.showSummary);

        if (needConfirm)

        {

            viewModel.confirmCancel(true, !root.checked)

        } else {

            viewModel.clickEnable(!root.checked)

        }

    }



    onResetBtnClicked: {

        viewModel.confirmReset()

    }



    expandComponent: VideoInPaintingView {

        enabled: root.checked && viewModel.enabled

        viewModel: root.viewModel

        repaintGroup: root.repaintGroup



        onHeightChanged: {

            root.dataHeight = height

        }

    }



    onCollapsedChanged: {

        if (!collapsed) {

            viewModel.trackingInPaintingVipFunctionDetails("show")

        }

    }



    Component.onCompleted: {

        IBrushManager.AddExcludeItem(repaintGroup ? IBrush.Type.kAigcRePainting: IBrush.Type.kAigcErasePainting, root)

    }



    Component.onDestruction: {

        IBrushManager.RemoveExcludeItem(repaintGroup ? IBrush.Type.kAigcRePainting: IBrush.Type.kAigcErasePainting, root)

    }

}


