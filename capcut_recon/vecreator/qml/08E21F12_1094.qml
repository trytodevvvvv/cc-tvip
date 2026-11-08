Eimport QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import Purchase

import VECreator

import FunctionPanel

import GeneralBizUI



FunctionAssistantPanelGroup {

    id: root

    property FunctionAssistantEyeCorrenctionViewModel viewModel: FunctionAssistantEyeCorrenctionViewModel {}



    functionIcon: "qrc:/TimeLine/resources/ToolBar/eye_correction.svg"

    functionText: (viewModel.checked && root.viewModel.progress < 100) ? (i18n.tr("pc_recommend_eye_progress").arg(root.viewModel.progress.toFixed(1))) : i18n.tr("pc_recommend_eye_contact")

    checked: viewModel.checked

    isMix: viewModel.mix

    visible: viewModel.visible

    showModified: viewModel.checked && viewModel.modified

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/eye_correction.webp"

    guideGifSettingName: "FunctionPanel/eye_correction.webp"

    guideText: i18n.tr("pc_recommend_eye_contact_hovertip")

    

    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn()

    }



    onApplyToAllClicked: {

        root.viewModel.clickApplyToAll()

    }

}
