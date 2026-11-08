Iimport QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import FusionUI

import GlobalSettingDialog

import VECreator

import GeneralBizUI



Rectangle {

    id: root

    color: LVColor.Black0B_BG_Level1

    readonly property real contentHMargin: 24

    readonly property real contentVMargin: 24

    readonly property real lineSpacing: 8

    property GlobalSettingDialogViewModel globalSettingDialogViewModel: null

    

    implicitHeight: contentLayout.implicitHeight + contentLayout.anchors.topMargin + contentLayout.anchors.bottomMargin

    radius: 6



    ColumnLayout {

        id: contentLayout

        spacing: root.lineSpacing

        anchors.fill:parent

        anchors.leftMargin: root.contentHMargin

        anchors.rightMargin: root.contentHMargin

        anchors.topMargin: root.contentVMargin

        anchors.bottomMargin: root.contentVMargin

        VECheckBox {

            id: noticeCheckBox

            width: Math.min(parent.width, implicitWidth)

            title: i18n.tr("pc_context_menu_setting")

            titleFont: LVFont.ButtonSemibold11

            checked: globalSettingDialogViewModel.enableContextMenuSettingItem

            onClicked: {

                globalSettingDialogViewModel.onClickShowContextMenuSwitch(checked)

            }

        }

        Text{

            Layout.maximumWidth: parent.width

            Layout.fillWidth: true

            Layout.preferredHeight: contentHeight

            Layout.leftMargin: 16

            Layout.rightMargin: 24

            text: globalSettingDialogViewModel.enableContextMenuPrivilegeEscalationRequired ? i18n.tr("pc_context_menu_setting_info_first") : i18n.tr("pc_context_menu_setting_info")

            color: LVColor.Text_Tertiary

            font: LVFont.OverlineRegularCom10

            wrapMode: Text.WordWrap

        }

    }

}


