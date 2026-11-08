_import QtQuick.Shapes

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import Purchase 1.0

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI

import HomeScene



Item {

    id: root

    property AdjustSettingHandleViewModel viewModel: null

    property var interactive: true

    readonly property real gapSize: 10

    height: enabledColorCurves.height + gapSize + 48 // 48 is the height of the tabContainer, and it needs to be counted, otherwise after the window is reduced, the range of the slider cannot cover the entire window.

    property bool videoEnableColorCurve: true // Distinguish between color wheels called from video or adjust

    onVisibleChanged: {

        if (viewModel) {

            viewModel.chromaPickFinished()

        }

    }



    LoadTipPanel {

        id: loadingImage

        anchors.fill: parent

        visible: !enabledColorCurves.visible

        isLoading: true



        anchors.centerIn: parent

        onSignalRetry: {

            isLoading = true

            viewModel.loadSmartColorPanelData(0);

        }

        Component.onCompleted: {}

    }



    PanelSettingsGroup{

        id:enabledColorCurves

        width: parent.width

        anchors {

            top: parent.top

            topMargin: gapSize

        }

        title: i18n.tr("pc_all_curves")

        deepLinkKey: FunctionPanelDeepLink.adjust_color_curves

        useReset: true

        useKeyFrame: false

        clip:false



        collapsible: false

        visible: viewModel.isAdjustMergeResourceLoaded

        checked: viewModel.colorCurvesEnableState === AdjustSettingHandleViewModel.CheckBoxOn

        isMix: viewModel.colorCurvesEnableState === AdjustSettingHandleViewModel.CheckBoxMix



        dataHeight:colorCurvesList.height

        // vipFeature: VipManager.isVipFeature(VECConstKeys.feature.video_color_curve)

        vipFeature: root.videoEnableColorCurve ? VipManager.isVipFeature(VECConstKeys.feature.video_color_curve) : VipManager.isVipFeature(VECConstKeys.feature.adjust_color_curve)

        onResetBtnClicked: {

            viewModel.resetAllColorCurves()

        }

        onCheckBtnClicked: {

            viewModel.setColorCurvesEnable(!checked)

        }

        Column {

            id: colorCurvesList

            spacing: gapSize

            width: parent.width

            anchors {

                top: enabledColorCurves.top

                topMargin: gapSize + 22

            }

            Repeater {

                id: allAdjustColorCurveItemView

                model: viewModel.colorCurvesData

                AdjustColorCurveItemView {

                    viewModel: root.viewModel

                    colorCurvesData: modelData

                    checked:enabledColorCurves.checked

                    onInteractiveChanged: {

                        for (let i=0; i<allAdjustColorCurveItemView.count; ++i) {

                            if (allAdjustColorCurveItemView.itemAt(i).interactive === false) {

                                root.interactive = false

                                return;

                            }

                        }

                        root.interactive = true;

                    }

                }

            }

        }

    }





}


