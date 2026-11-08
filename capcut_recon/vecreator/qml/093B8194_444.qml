import QtQuick

import QtQuick.Controls

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator





OnlineResourceInfoView {

    id:root

    property AiShortsSubtitleItem viewModel : null

    baseViewModel: viewModel

    width: 62

    height: 62

    favbtnVisible: false

    contentBGColor: "#242424"

    isOpenContentBG: true

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

}


