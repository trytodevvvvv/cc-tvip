import QtQuick

import QtQuick.Controls

import GeneralBiz

import GeneralBizUI



import VECreator

import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI

import PersonalPage



OnlineResourceInfoView {

    id: root

    property CollectionStickerItemViewModel viewModel: null

    baseViewModel: viewModel

    importBtnVisible: viewModel != null ? viewModel.importBtnVisible : true

    favbtnVisible: false

    useStaticCover: viewModel != null ? viewModel.useStaticCover : false

    selectBorderVisible: viewModel != null ? viewModel.selectBorderVisible : true

    addTipsText: ""

    itemDragUseImageSource:true

}




