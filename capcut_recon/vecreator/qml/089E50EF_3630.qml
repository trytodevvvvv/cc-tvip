-import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import VECreator

import GeneralBizUI





import account_service

import FunctionPanel

import Purchase 1.0

import Qt5Compat.GraphicalEffects

import Player

import VipBiz



Item {

    id: root

    height: 22



    property AIAccurateRecognizeViewModel viewModel: null



    property alias titleColor: aiAccurateRecognizeLabel.textColor

    property alias titleFont: aiAccurateRecognizeLabel.textFont

    property int verticalGap: 8



    // Title + Description

    PanelLabelAndTip {

        id: aiAccurateRecognizeLabel



        anchors {

            left: parent.left

            verticalCenter: parent.verticalCenter

        }



        height: 22

        width: Math.min(parent.width - applyBtn.width - 4 - vipIcon.width - 4, aiAccurateRecognizeLabel.textImplicitWidth + 14)



        textColor: LVColor.Grey5

        textFont: LVFont.ButtonRegular11

        textContent: viewModel.useNewTitle ? i18n.tr("pc_ai_accurate_mode") : i18n.tr("pc_ai_personalization_mode")

        tipContent: i18n.tr("pc_ai_accurate_mode_guide")

    }



    // VIP ID

    VipFeatureIcon {

        id: vipIcon



        anchors {

            left: aiAccurateRecognizeLabel.right

            leftMargin: 4

            verticalCenter: parent.verticalCenter

        }



        vipIdentifier: vip.ai_accurate_recognition

        sceneType: VipFeatureIconType.UseScene_entry

        mouseAreaCursorShape: Qt.ArrowCursor

    }



    // Enable button

    QUIShapeRectangle {

        id: applyBtn



        color: "#3B3B3B"

        leftTopRadius: 4

        leftBottomRadius: 4

        rightTopRadius: 4

        rightBottomRadius: 4



        anchors {

            right: parent.right

            verticalCenter: parent.verticalCenter

        }



        height: 22

        width: 8 + buttonTitle.implicitWidth + 2 + cellIcon.width + 4



        Text {

            id: buttonTitle

            anchors {

                left: parent.left

                leftMargin: 8

                verticalCenter: parent.verticalCenter

            }

            font: LVFont.ButtonSemibold11

            color: LVColor.White0

            wrapMode: Text.WordWrap

            verticalAlignment: Text.AlignVCenter

            text: root.viewModel? (root.viewModel.isAIAccurateRecognizeEnable? i18n.tr("pc_ai_accurate_mode_on") : i18n.tr("pc_ai_accurate_mode_off")) : i18n.tr("pc_ai_accurate_mode_off")

        }



        Image {

            id: cellIcon



            anchors {

                verticalCenter: parent.verticalCenter

                right: parent.right

                rightMargin: 4

            }

            width: 8

            height: 8

            source: "qrc:/GeneralBizUI/resources/controls/tab_control/btnArrowDownFold.svg"

            sourceSize.width: width * 2

            sourceSize.height: height * 2

            visible: true

            rotation: {

                if (root.viewModel && root.viewModel.settingWinShow) {

                    return 180

                } else{

                    return 0

                }

            }

        }

        MouseArea {

            anchors.fill: parent

            hoverEnabled: true



            onClicked: {

                if (root.viewModel) {

                    var point = applyBtn.mapToGlobal(applyBtn.width, applyBtn.height);

                    root.viewModel.showWindow(point.x - 284, point.y + root.verticalGap)

                }

            }

        }

    }

}


