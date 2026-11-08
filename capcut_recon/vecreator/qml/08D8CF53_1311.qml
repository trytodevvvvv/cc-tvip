import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FunctionPanel



import VECreator

import GeneralBizUI

import FusionUI

PanelSettingCommonViewContentColumn {

    id: root



    property DraftInspectorVideoInTemplateAudioViewModel viewModel: DraftInspectorVideoInTemplateAudioViewModel{}

    property var hintTextVisible: !(viewModel.volumeEnabled)



    Text {

        id: hintText

        anchors {

            top: parent.top

            left: parent.left

            leftMargin: 12

            topMargin: 12

        }

        text: i18n.tr("pc_template_editor_unlock_bbefore_modify")

        color: LVColor.Grey1

        font: LVFont.SubtitleRegular11

        visible: hintTextVisible

    }



    ParamSettingSliderView {

        id: volumeSlider

        enabled: !hintTextVisible

        anchors {

            top: hintTextVisible ? hintText.bottom : parent.top

            left: parent.left

            right: parent.right

            topMargin: 16

            leftMargin: 12

            rightMargin: 12

        }

        

        width: parent.width

        

        text: i18n.tr("volume")

        curValue: 0

        minValue: -60

        maxValue: 20

        minRangeValue:-60

        minRangeText: "-
