import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator





OnlineResourceInfoView {

    id:root

    property LutInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 120

    height: 80



    onRightClicked: {

        rightMenu.popup()

        if (viewModel) {

            viewModel.rightBtnClicked()

        }

    }



    onDragStarted: {

        if (LVSystemInfo.isMobile)

            rightMenu.close()

    }



    LVMenu {

        id: rightMenu

        modal: true

        Action {

            text: i18n.tr("pc_delete")

            onTriggered: {

                if (viewModel) {

                    viewModel.remove("menu")

                }

            }

        }

    }

    

    onViewModelChanged: {

        if (viewModel) {

            viewModel.qmlInit()

            //viewModel.imageLoading()

        }

    }

}


