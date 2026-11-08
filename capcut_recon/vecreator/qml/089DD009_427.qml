import QtQuick

import QtQuick.Controls

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator





OnlineResourceInfoView {

    id:root

    property OnlineTextTemplateInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    isOpenContentBG: true

    contentBGColor: "#242424"

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }}


