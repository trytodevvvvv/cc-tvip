import QtQuick

import QtQuick.Controls

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator





OnlineResourceInfoView {

    id:root

    property LyricsTemplateCellViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    isOpenContentBG: true

    contentBGColor: "#242424"

    importBtnVisible: false

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

}
