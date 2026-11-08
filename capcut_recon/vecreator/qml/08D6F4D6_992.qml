import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import Player

import Purchase



import VECreator

import GeneralBizUI

LoadTipPanel {

    id: loadingImage

    property int groupId: -1

    color: LVColor.Clear

    visible: true

    isLoading: true

    onSignalRetry: {

        isLoading = true

        if(groupId < 0){

            beautyPanelLoader.item.isLoading = true

            // GroupId less than 0 is equal to clicking on the manual face-slimming and loading retry

            // Manual face slimming is actually built-in, but it depends on skin-wearing resources in beauty

            // Reload beauty directly here

            groupId = viewModel.newUI ? VideoBeautySettingViewModel.BeautySkinManagementGroup : VideoBeautySettingViewModel.BeautyGroup

        }

        viewModel.LoadPanelData(groupId)

    }

}


