import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

import GeneralBizUI

import PopupWndMgr

Text {

    id: root

    Layout.topMargin: 4

    Layout.alignment: Qt.AlignHCenter

    text: i18n.tr("pc_cloud_open_auto_network_setting_text") + "<a style='text-decoration:none;color:#00c1cd' href=\"open_global_settings\">" + i18n.tr("pc_cloud_open_auto_network_setting_button") + "</a>"

    color: LVColor.Text_Placeholder

    font: LVFont.SubtitleRegular12

    textFormat: Text.RichText

    verticalAlignment: Text.AlignVCenter

    onLinkActivated: {

        VEUtils.backupUtils.showSettingDialog(root.Window.window)

    }

}


