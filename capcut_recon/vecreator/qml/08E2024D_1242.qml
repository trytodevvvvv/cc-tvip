import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import Purchase

import VECreator

import FunctionPanel

import GeneralBizUI



FunctionAssistantPanelGroup {

    id: root

    property FunctionAssistantLoudnessNormalizeViewModel viewModel: FunctionAssistantLoudnessNormalizeViewModel {}

    functionIcon: "qrc:/TimeLine/resources/ToolBar/normalize_loudness2.svg"

    functionText: (viewModel.checked && root.viewModel.progress < 100) ? (i18n.tr("pc_recommend_volume_consistent_progress").arg(root.viewModel.progress.toFixed(1))) : i18n.tr("pc_recommend_volume_consistent")

    checked: viewModel.checked

    isMix: viewModel.mix

    showModified: viewModel.checked && (viewModel.modified || viewModel.failed) && (root.viewModel.progress >= 100)

    visible: viewModel.visible

    isDisable: viewModel.disable

    isFailed: viewModel.failed

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/loudness.webp"

    guideGifSettingName: "FunctionPanel/loudness.webp"

    guideText: i18n.tr("pc_recommend_loudness_normalization_hovertip")



    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn();

    }



    onApplyToAllClicked: {

        root.viewModel.clickApplyToAll()

    }

}
