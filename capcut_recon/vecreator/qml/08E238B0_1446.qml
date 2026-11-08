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

    property FunctionAssistantRetouchViewModel viewModel: FunctionAssistantRetouchViewModel {}

    property FunctionAssistantImageItemListModel imageListModel: FunctionAssistantImageItemListModel{}



    Component.onCompleted: {

        viewModel.addListModel(imageListModel)

    }

    visible: viewModel.visible

    functionIcon: "qrc:/TimeLine/resources/ToolBar/retouch.svg"

    functionText: i18n.tr("pc_recommend_retouch")

    checked: viewModel.checked

    showRecommend: (!viewModel.checked && imageListModel.count > 0)

    recommendText: i18n.tr("pc_recommend_auto_adjust_scenes")

    guideText: i18n.tr("pc_recommend_retouch_hovertip")

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/retouch.webp"

    guideGifSettingName: "FunctionPanel/retouch.webp"

    model: imageListModel

    showGoTo: true



    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn();

    }



    onApplyToAllClicked: {

        root.viewModel.clickApplyToAll()

    }



    onImageListClicked: function(index) {

        root.viewModel.imageClicked(index, "look_better", "retouch")

    }



    onExpandRecommend: function(expand) {

        root.viewModel.expandRecommend(expand, "look_better", "retouch")

    }

}
