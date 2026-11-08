@import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import Purchase

import VECreator

import FunctionPanel

import GeneralBizUI

import MaterialPanel



FunctionAssistantPanelGroup {    

    id: root

    property FunctionAssistantCaptionOptViewModel viewModel: FunctionAssistantCaptionOptViewModel {}



    functionIcon: "qrc:/TimeLine/resources/ToolBar/caption_opt.svg"

    functionText: i18n.tr("pc_recommend_style_captions")

    //checked: viewModel.checked

    //isMix: viewModel.mix    

    showRecommend: false

    //recommendText: "Some visuals can be improved"

    //showModified: viewModel.checked && viewModel.modified

    visible: viewModel.visible

    showGoTo: true

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/caption_opt.webp"

    guideGifSettingName: "FunctionPanel/caption_opt.webp"

    guideText: i18n.tr("pc_recommend_style_captions_hovertip")



    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn();

    }



    // onApplyToAllClicked: {

    //     root.viewModel.clickApplyToAll();

    // }

}
