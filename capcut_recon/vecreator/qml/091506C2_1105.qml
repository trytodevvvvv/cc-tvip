	import QtQuick

import QtQuick.Layouts

import FusionUI



import GeneralBiz

import GeneralBizUI

import Export

ColumnLayout {

    id: root



    property ExportCloudAutoBackupOptionsPanelViewModel viewModel: ExportCloudAutoBackupOptionsPanelViewModel{}

    property TrackingReportHelper trackingReportHelper: TrackingReportHelper{}



    width: parent.width

    visible: !appContext.isEnterpriseEdition && CloudAutoBackupManager.settings.hitExportedBackupExperiment

    spacing: 11



    LVCheckBox {

        id: backupCheckBox

        enabled: root.viewModel.videoChecked

        checked: CloudAutoBackupManager.settings.uploadExportedVideos && backupCheckBox.enabled

        text: i18n.tr("pc_sync_exported_video_to_space")

        onVisibleChanged: {

            if (backupCheckBox.visible) {

                trackingReportHelper.invokeReport("cloud_exported_auto_backup", JSON.stringify({

                    action_type: "switch_show"

                }));

            }

        }

        onCheckedChanged: {

            if (!root.viewModel.videoChecked) {

                // 
