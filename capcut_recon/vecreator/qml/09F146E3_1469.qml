import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import QtQuick.Window

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI



import VECreator

import HomeScene

LVInfoDialog {

    id: root



    property ProjectConfigColorSpaceTipsViewModel configViewModel: viewModel

    property var viewModel: null



    checkBoxText: i18n.tr("pc_no_more_reminders_in_this_item")

    deleteOnClose: false

    mainText: i18n.tr("pc_color_space_is_not_uniform")

    confirmBtnText: i18n.tr("pc_automatic_adaptation")

    cancelBtnText: i18n.tr("pc_refuse")

    subText: configViewModel.tipsType === ProjectConfigColorSpaceTipsViewModel.HDR2SDR ? i18n.tr("pc_detect_imported_footage_as_hdr_color_space") : configViewModel.tipsType === ProjectConfigColorSpaceTipsViewModel.SDR2HDR ? i18n.tr("pc_detect_imported_footage_as_sdr_color_space_footage") : configViewModel.tipsType === ProjectConfigColorSpaceTipsViewModel.HLG2PQ ? i18n.tr("pc_detect_imported_footage_as_hdr_color_space_footage") : i18n.tr("pc_detected_imported_footage_as_pq_hdr_color_space_footage_a")



    onCheckedChanged: {

        configViewModel.doNotRemind = checked;

    }

    onClosing: {

        if (viewModel) {

            viewModel.close();

        }

    }

    onConfirmBtnClicked: {

        configViewModel.confirmBtnClicked();

    }

    onCancelBtnClicked: {

        configViewModel.cancelBtnClicked();

    }

}


