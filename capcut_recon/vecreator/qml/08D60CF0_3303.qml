import FusionUI

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import VECreator

import GeneralBiz

import GeneralBizUI

import HomeScene

import VipBiz



PanelSettingsGroup {

    id: root



    property VideoNoiseReductionViewModel viewModel : VideoNoiseReductionViewModel{}

    readonly property real itemMargin: 12

    readonly property real margin: 12

    readonly property real rowSpacing: 16

    readonly property real rowHeight: 22

    readonly property real valueLeftMargin: CAPCUT ? 68 : 56



    title: VECContext.copywritingABTest() ? i18n.tr("pc_new_reduce_noise"):i18n.tr("pc_video_noise_reduction")

    dataHeight: expandComponentLoader.implicitHeight

    width: parent.width

    useReset: false

    useKeyFrame: false

    alignKeyFrame: true

    vipIdentifier: vip.vip_feature_video_denoise

    useSummary: true

    summary: viewModel.algState.summary

    checked: viewModel.algState.enabled === VECConstKeys.CheckBoxOn

    isMix: viewModel.algState.enabled === VECConstKeys.CheckBoxMix

    limitSummaryWidth: CAPCUT



    property bool realVisible: visible && parent.visible



    onCheckBtnClicked: {

        vip.trackVipFunctionDetails(vip.vip_feature_video_denoise, "click")

        viewModel.clickEnable(!checked)

    }

    onRealVisibleChanged: {

        if (realVisible) {

            vip.trackVipFunctionDetails(vip.vip_feature_video_denoise, "show")

            TrackingEventHelper.report_function_edit_page_vip_subscript_action_tracking("show", i18n.tr("pc_video_noise_reduction"), "")

        }

    }

    onVipIconClicked: {

        TrackingEventHelper.report_function_edit_page_vip_subscript_action_tracking("click", i18n.tr("pc_video_noise_reduction"), "")

    }

    onVisibleChanged: {

        if (visible) {

            viewModel?.reportShow()

        }

    }

    function hideAllPopup() {

        expandComponentLoader.item?.hideAllPopup()

    }





    expandComponent: Item {

        height: root.rowHeight

        enabled: root.checked

        PanelTableRowItem {

            text: VECContext.copywritingABTest() ? i18n.tr("pc_new_basic_level") : i18n.tr("strength_pc")

            contentItem: VEComboBox {

                id: noiseReductionLevelSeletor

                property bool __focusable: true

                items: [i18n.tr("weak_pc"), i18n.tr("strong_pc")]

                height: root.rowHeight

                popUpClosePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

                onSelectIndexChanged: {

                    root.viewModel.updateNoiseReductionLevel(selectedIndex)

                }

            }

        }



        Connections {

            target: viewModel

            function onNoiseReductionLevelChanged(value){

                noiseReductionLevelSeletor.selectedIndex = value

            }

            function onNoiseReductionLevelMixChanged(value){

                noiseReductionLevelSeletor.isMix = value

            }

            Component.onCompleted: {

                onNoiseReductionLevelChanged(viewModel.noiseReductionLevel)

                onNoiseReductionLevelMixChanged(viewModel.noiseReductionLevelMix)

            }

        }

    }

}


