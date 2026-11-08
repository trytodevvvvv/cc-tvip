jimport QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import Purchase

import VECreator

import FunctionPanel

import GeneralBizUI



FunctionAssistantPanelGroup {    

    id: root

    property FunctionAssistantColorCorrectionViewModel viewModel: FunctionAssistantColorCorrectionViewModel {}



    isDisable: viewModel.disable

    visible: viewModel.visible

    functionIcon: "qrc:/TimeLine/resources/ToolBar/color_match.svg"

    functionText: i18n.tr("pc_recommend_color_match")

    isMix: viewModel.checked && viewModel.mix

    checked: viewModel.checked

    showModified: viewModel.checked && viewModel.modified

    showSettings: viewModel.checked

    guideText: i18n.tr("pc_recommend_color_match_hovertip")

    guideGif: "qrc:/FunctionPanel/resources/function_assistant/color_correction.webp"

    guideGifSettingName: "FunctionPanel/color_correction.webp"

    settingComponent: Item {

        Image {

            id: targetImage

            anchors {

                left: parent.left

                top: parent.top

            }

            width: 22

            height: 22

            source: viewModel.colorMatchData.targetPicturePath

            fillMode: Image.PreserveAspectCrop

            cache: false

            sourceSize: Qt.size(width * 2, height * 2)

            layer.enabled: true



            layer.effect: OpacityMask {

                maskSource: Rectangle {

                    anchors.centerIn: parent

                    height: targetImage.height

                    radius: 2

                    width: targetImage.width

                }

            }

            LVToolTip {

                anchors.fill: parent

                text: i18n.tr("pc_recommend_change_reference_image")               

            }

            MouseArea {

                anchors.fill: parent

                acceptedButtons: Qt.LeftButton

                cursorShape: Qt.PointingHandCursor

                onClicked: (mouse) => {

                    root.viewModel.editTargetPicutre(1)

                }

            }

        }

        ParamSettingSliderViewEx {

            anchors {

                left: targetImage.right

                leftMargin: 8

                right: parent.right

                verticalCenter: parent.verticalCenter

            }

            isWrap: false

            keyFrameVisible: false

            keyFrameEnabled: false

            height: 22

            kLeftMargin: 0

            backgroundColor: LVColor.Transparency_White_008

            spinBoxLeftMargin: 8

            sliderHandleViewModel: root.viewModel

            commonSliderInfo: root.viewModel.colorMatchData.intensity

        }

    }

    onCheckBtnClicked: {

        root.viewModel.clickCheckBtn();

    }

    onApplyToAllClicked: {

        root.viewModel.clickApplyToAll()

    }

}
