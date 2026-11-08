Zimport QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import Purchase

import VECreator

import FunctionPanel

import GeneralBizUI



FunctionAssistantPanelGroup {    

    id: root

    property FunctionAssistantAutoAdjustViewModel viewModel: FunctionAssistantAutoAdjustViewModel {}

    property FunctionAssistantImageItemListModel imageListModel: FunctionAssistantImageItemListModel{}



    Component.onCompleted: {

        viewModel.addListModel(imageListModel)

    }

    isDisable: viewModel.disable

    visible: viewModel.visible

    functionIcon: "qrc:/TimeLine/resources/ToolBar/auto_adjust.svg"

    functionText: i18n.tr("pc_recommend_auto_adjust")

    isMix: viewModel.mix

    checked: viewModel.checked

    showRecommend: (!viewModel.checked && imageListModel.count > 0)

    recommendText: i18n.tr("pc_recommend_auto_adjust_scenes")

    showModified: viewModel.checked && viewModel.modified

    showSettings: viewModel.checked

    guideText: i18n.tr("pc_recommend_auto_adjust_hovertip")

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/auto_adjust.webp"

    guideGifSettingName: "FunctionPanel/auto_adjust.webp"

    model: imageListModel

    settingComponent: Item {

        ParamSettingSliderViewEx {

            anchors {

                left: parent.left

                right: parent.right

                verticalCenter: parent.verticalCenter

            }

            isWrap: false

            keyFrameVisible: false

            keyFrameEnabled: false

            height: 22

            kLeftMargin: 0

            sliderHandleViewModel: root.viewModel

            commonSliderInfo: root.viewModel.smartColorData.intensity

        }

    }



    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn();

    }



    onApplyToAllClicked: {

        root.viewModel.clickApplyToAll()

    }



    onImageListClicked: function(index) {

        root.viewModel.imageClicked(index, "look_better", "auto_adjust")

    }



    onExpandRecommend: function(expand) {

        root.viewModel.expandRecommend(expand, "look_better", "auto_adjust")

    }

}
