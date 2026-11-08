import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import VECreator



import GeneralBizUI





OnlineResourceInfoView {

    id:root

    // property AdjustPresetInfoViewModel viewModel : null

    property SmartRelightPresetInfoViewModel viewModel : null

    property bool enableUploadBrandResource: !CAPCUT && BrandKitManager.hasUploadPermission



    importBtnVisible: false



    baseViewModel: viewModel

    width: 62

    height: 62

    opacity: viewModel?.disableBrandMaterialUse(true) ? 0.3 : 1



    onRightClicked: {

        rightMenu.popup()

        if (viewModel && !viewModel.isBrandPreset) {

            viewModel.rightBtnClicked()

        }

    }



    LVMenu {

        id: rightMenu

        modal: true

        LVMenuItem {

            id: renameAction

            text: i18n.tr("rename")

            enabled: viewModel ? viewModel.canModifyByCurrentUser() : false

            onTriggered: {

                if (viewModel) {

                    viewModel.rename("menu")

                }

            }



            LVToolTip {

                anchors.fill: parent

                visible: !renameAction.enabled && viewModel.isBrandPreset

                text: i18n.tr("pc_right_change_cannot")

            }

        }



        LVMenuItem {

            text: i18n.tr("pc_delete")

            enabled: viewModel ? viewModel.canModifyByCurrentUser() : false

            onTriggered: {

                if (viewModel) {

                    viewModel.remove("menu")

                }

            }



            LVToolTip {

                anchors.fill: parent

                visible: !renameAction.enabled && viewModel.isBrandPreset

                text: i18n.tr("pc_right_change_cannot")

            }

        }

    }

    

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

}




