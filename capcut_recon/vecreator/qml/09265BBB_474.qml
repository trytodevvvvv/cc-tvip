import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator

import TextEditor



OnlineResourceInfoView {

    id:root

    property TextEditorTextTemplateInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    isOpenContentBG: true

    contentBGColor: "#242424"

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

}


