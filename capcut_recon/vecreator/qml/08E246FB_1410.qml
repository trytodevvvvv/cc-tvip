import QtQuick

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

    property AutoCaptionViewModel autoCaptionviewModel: AutoCaptionViewModel{}

    property FunctionAssistantAutoCaptionViewModel viewModel: FunctionAssistantAutoCaptionViewModel {}

    property TextEditSettingPanelModel panelModel: TextEditSettingPanelModel {}



    Component.onCompleted: {

        if(viewModel) {

            viewModel.addSubViewModel(autoCaptionviewModel)

            viewModel.addSubViewModel(panelModel)

        }

    }

    functionIcon: "qrc:/TimeLine/resources/ToolBar/auto_caption.svg"

    functionText: i18n.tr("pc_recommend_captions")

    checked: viewModel.checked

    //isMix: viewModel.mix    

    showRecommend: false

    //recommendText: "Some visuals can be improved"

    //showModified: viewModel.checked && viewModel.modified

    visible: viewModel.visible

    showGoTo: true

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/auto_caption.webp"

    guideGifSettingName: "FunctionPanel/auto_caption.webp"

    guideText: i18n.tr("pc_recommend_captions_hovertip")



    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn();

    }



    onApplyToAllClicked: {

        root.viewModel.applyToAll()

    }

}
