import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import FunctionPanel

import VECreator



import GeneralBizUI

Item {

    id: root



    readonly property real rowHeight: 22

    readonly property real rowSlideHeight: 26

    readonly property real rowSpacing: 16

    readonly property real defaultSpacing: 0

    property TCTextEditStyleSettingSubViewModel baseViewModel

    property real rightMargin: 12

    property real labelWidth: 70

    property bool keyFrameVisible: false



    width: parent.width

    height: rowSlideHeight



    Connections {

        target: baseViewModel



        function onLetterSpacingChanged() {

            var value = baseViewModel.letterSpacing * 20

            if (value !== spacingSlider.curValue) {

                spacingSlider.curValue = value

            }



            if (baseViewModel.isMultiSelect && baseViewModel.isLetterSpacingMixed()) {

                spacingSlider.isMix = true

                spacingSlider.curValue = 0

            } else {

                spacingSlider.isMix = false

            }

        }

    }



    Label {

        id: spacingLabel

        width: labelWidth

        height: parent.height

        horizontalAlignment: Label.AlignLeft

        verticalAlignment: Label.AlignVCenter



        anchors {

            left: parent.left

            top: parent.top

        }

        color: LVColor.Text_Primary

        font: LVFont.ButtonRegular11

        text: i18n.tr("word_spacing_pc_ugc")

        opacity: 1



        elide: Text.ElideRight



        LVToolTip {

            anchors.fill: parent

            visible: parent.truncated

            text: parent.text

        }



        MouseArea{

            anchors.fill: parent

            cursorShape: Qt.PointingHandCursor

            enabled: true

            onDoubleClicked:  {

                if(!spacingSlider.isMix && spacingSlider.curValue === root.defaultSpacing)

                    return

                baseViewModel.acceptLetterSpacing(root.defaultSpacing / 20)

            }

        }

    }



    VESpinBoxSlider {

        id: spacingSlider

        width: parent.width ///- spacingLabel.width

        height: root.rowHeight

        curValue: 0

        minValue: -10

        maxValue: 100

        maxEditValue: 100

        minEditValue: -10

        alignmentLimit:false

        separateEditLimit:true

        textInputDecimals: 0

        sliderType: VESpinBoxSlider.SliderType.Normal

        throttleInterval: 30



        anchors {

            left: spacingLabel.right

            right: root.keyFrameVisible ? transparentKeyFrameFlag.left : parent.right

            verticalCenter: parent.verticalCenter

            rightMargin: root.rightMargin

        }



        onValueChanged: {

            baseViewModel.letterSpacing = spacingSlider.curValue / 20

        }

        onAccepted: {

            baseViewModel.acceptLetterSpacing(spacingSlider.curValue / 20)

        }

    }



    VEKeyFrame {

        id: transparentKeyFrameFlag

        anchors {

            verticalCenter: parent.verticalCenter

            right: parent.right

        }

        keyFrameEnabled: false

        visible: root.keyFrameVisible

    }

}

       


