3import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator



OnlineResourceInfoView {

    id: root

    property BrandStickerInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    opacity: viewModel?.disableBrandMaterialUse(true) ? 0.3 : 1

    contentBGColor: "#242424"

    isOpenContentBG: true

    favbtnVisible: false

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }



    property int cloudFileLoadingExperienceGroup: viewModel ? viewModel.cloudFileLoadingExperienceGroup : 0 //  0 default; 1 exp1; 2 exp2

    downloadBtnVisible: root.cloudFileLoadingExperienceGroup != 1 // 
