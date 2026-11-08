import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FunctionPanel



import VECreator

import GeneralBizUI

PanelSettingCommonViewContentItem {

    id: root



    property TemplateInspectorSettingAudioViewModel viewModel: TemplateInspectorSettingAudioViewModel{}

    

    ParamSettingSliderView {

        id: volumeSlider

        

        anchors {

            top: parent.top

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
