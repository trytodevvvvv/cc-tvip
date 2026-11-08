import QtQuick

import QtQuick.Controls

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator





OnlineResourceInfoView {

    id:root

    property OnlineTextInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    contentBGColor: "#242424"

    isOpenContentBG: true

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

}


