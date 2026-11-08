import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator



OnlineResourceInfoView {

    id: root

    property BrandMediaInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 120

    height: 80

    favbtnVisible: false

    opacity: viewModel?.disableBrandMaterialUse(true) ? 0.3 : 1

    property int cloudFileLoadingExperienceGroup: viewModel ? viewModel.cloudFileLoadingExperienceGroup : 0 //  0 default; 1 exp1; 2 exp2

    downloadBtnVisible: root.cloudFileLoadingExperienceGroup != 1 // 
