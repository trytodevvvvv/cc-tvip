-import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import FusionUI

import VECreator

import ArticleVideo

import AigcService



Item{

    id: root

    property var aiPromptFormItemViewModel: null



    property int selectedScriptModeIndex: 0

    property bool verticalOrientation: true

    property bool requaredInput: aiPromptFormItemViewModel ? aiPromptFormItemViewModel.item_model.required : false

    property string labelText: aiPromptFormItemViewModel ? aiPromptFormItemViewModel.item_model.label : ""

    

    // 
