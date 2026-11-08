import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import FunctionPanel



import VECreator

import GeneralBizUI



// bending

PanelSettingsGroup {

    id: root

    width: parent.width

    title: i18n.tr("pc_text_bend")

    deepLinkKey: FunctionPanelDeepLink.text_curve

    useReset: true

    enabled: panelModel.isAigcTextTemplate ? false : panelModel.curveEnabled

    opacity: panelModel.isAigcTextTemplate ? 0.3 : 1

    disableCheckHint: panelModel.curveTip



    property TextEditSettingPanelModel panelModel

    property PanelKeyframeMgr keyframeMgr

 

    visible: panelModel.curveVisible

	checked: panelModel.curveChecked

	isMix: panelModel.isCurveCheckedMixed

    collapsed: checked ? false : true

	dataHeight: expandComponentLoader.implicitHeight

    

	useKeyFrame: panelModel.useKeyFrame

    keyFrameEnabled:keyframeMgr.keyFrameEnabled

    parentViewModel : keyframeMgr

	propertyTypeGroup: [QmlKeyframe.KFTypeTextCurveAngle]

    materialID: panelModel.keyframeMaterialId



	readonly property var defaultCurveAngle: 72



    function fuzzyCompare(a, b) {

        return Math.abs(a - b) < 0.000001;

    }



    onEnabledChanged: {

        if (!enabled) {

            collapsed = true

        }

    }



    readonly property real rowHeight: 22

    readonly property real sliderSpacing: 8

    readonly property real valueLeftMargin: CAPCUT ? 68 : 56



    // Hide all menus

    function hideAllPopup() {

    }





    Component.onCompleted: {

    }



    onResetBtnClicked:{

        expandComponentLoader.active = true

        if (expandComponentLoader.item.isDefaultSetting()) {

            return

        }



        baseViewModel.clearCurveKeyFrame()

		panelModel.acceptCurveAngle(defaultCurveAngle)

    }



	onCheckBtnClicked: {

		panelModel.acceptCurveChecked(!checked)

    }



    expandComponent: Column {

        spacing: root.sliderSpacing



        function isDefaultSetting() {

            return fuzzyCompare(curveAngleSlider.curValue, defaultCurveAngle)

                && !panelModel.hasKeyFrames(propertyTypeGroup)

				&& !curveAngleSlider.isMix

        }



        Connections {

            target: root.panelModel



	    	function onCurveAngleChanged() {

	    		var newValue = panelModel.curveAngle

	    		if (newValue !== curveAngleSlider.curValue) {

	    			curveAngleSlider.curValue = newValue

                }



	    		if (panelModel.isCurveAngleMixed()) {

	    			curveAngleSlider.isMix = true

	    			curveAngleSlider.curValue = 72

                } else {

	    			curveAngleSlider.isMix = false

                }

            }



            Component.onCompleted: {

                onCurveAngleChanged()

            }

        }



        Row {

            id: curveStyleItem

            height: 78

            width: parent.width

            spacing: 16

            component CurveStyleCellItem: Rectangle {

                id: curveStyleCellItem

                property real borderWidth: 1.5

                property url imageSource: ""

                property bool isSelected: false

                property bool enabled: false

                signal itemClicked



                color: LVColor.Fill_Background_Level5

                opacity: enabled ? 1 : 0.3

                height: 62

                width: 62

                radius: 8

                border {

                    color: LVColor.Brand_Primary_Default

                    width: isSelected ? borderWidth : 0

                }

                Image {

                    anchors.centerIn: parent

                    asynchronous: true

                    source: imageSource

                    width: 62

                    height: 62

                    sourceSize: Qt.size(width, height)

                }

                MouseArea {

                    anchors.fill: parent

                    enabled: curveStyleCellItem.enabled

                    onClicked: {

                        itemClicked();

                    }

                }

            }

            CurveStyleCellItem {

                id: defaultCurveStyle

                enabled: root.checked

                isSelected: true

                imageSource: "qrc:/FunctionPanel/resources/Text/Align/text_curve.svg"

                anchors.verticalCenter: parent.verticalCenter

            }

        }



		ParamSettingSliderView {

			id: curveAngleSlider

            width: parent.width



            text: i18n.tr("pc_text_bend_degree")

			curValue: panelModel.curveAngle

			minValue: -360

			maxValue: 360

            maxEditValue: 9999

            minEditValue: -9999

            textInputDecimals: 0

            sliderType: VESpinBoxSlider.SliderType.DualWay

            throttleInterval: 30

            unitChar: "
