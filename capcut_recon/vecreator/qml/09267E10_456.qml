import QtQuick

import QtQuick.Controls

import FusionUI

import  MaterialPanel

import VECreator

import TextEditor



import GeneralBizUI



OnlineResourceInfoView {

    id:root

    property TextEditorPresetTextTemplateInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    isOpenContentBG: true

    contentBGColor: "#242424"



	onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }}






