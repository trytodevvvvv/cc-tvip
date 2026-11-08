import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import GeneralBiz

import FusionUI

import HomeScene

import Update



import VECreator

import GeneralBizUI

import MaterialPanel

LVMenu {

    property PersonalAdjustPresetRightMenuViewModel viewModel: null



    modal: true



    LVMenuItem {

        id: renameAction

        text: i18n.tr("rename")

        enabled: true

        onTriggered: {

            if (viewModel) {

                viewModel.rename("menu")

            }

        }



        LVToolTip {

            anchors.fill: parent

            visible: !renameAction.enabled && viewModel.isBrandPreset

            text: i18n.tr("pc_brand_other_modify_unavailable")

        }

    }



    LVMenuItem {

        text: i18n.tr("pc_delete")

        enabled: true

        onTriggered: {

            if (viewModel) {

                viewModel.remove("menu")

            }

        }



        LVToolTip {

            anchors.fill: parent

            visible: !renameAction.enabled && viewModel.isBrandPreset

            text: i18n.tr("pc_brand_other_modify_unavailable")

        }

    }



}
