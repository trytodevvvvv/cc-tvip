import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

ColumnLayout {

    id: root

    spacing: 0



    Text {

        Layout.topMargin: 24

        Layout.alignment: Qt.AlignHCenter

        visible: CloudAutoBackupManager.settings.currentDeviceEnabled

        text: {

            if (mobileWifiText.visible) {

                return i18n.tr("pc_cloud_empty_open_auto_button") + i18n.tr("pc_cloud_empty_open_auto_text")

            } else {

                return "<a style='text-decoration:none;color:#00c1cd' href=\"open_global_settings\">" + i18n.tr("pc_cloud_empty_open_auto_button") + "</a>" + i18n.tr("pc_cloud_empty_open_auto_text")

            }

        }

        color: LVColor.Text_Placeholder

        font: LVFont.SubtitleRegular12

        textFormat: Text.RichText

        verticalAlignment: Text.AlignVCenter

        onLinkActivated: {

            VEUtils.backupUtils.showSettingDialog(root.Window.window)

        }

    }



    CloudSpaceBackupMobileWifiText {

        id: mobileWifiText

        visible: CloudAutoBackupManager.settings.hasBackupMobileWifiDevice

            && CloudAutoBackupManager.settings.currentDeviceEnabled

    }



    CloudSpaceBackupWarning {

        visible: CloudAutoBackupManager.settings.lowVersionDeviceCount > 0 

            && CloudAutoBackupManager.settings.lowVersionNotifyControl

            && CloudAutoBackupManager.settings.currentDeviceEnabled

        Layout.topMargin: 24

        Layout.bottomMargin: 24

    }



    Item {

        Layout.fillWidth: true

        Layout.fillHeight: true

    }

}


