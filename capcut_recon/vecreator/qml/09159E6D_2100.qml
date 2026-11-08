 import QtQuick

import FusionUI



import GeneralBiz

import GeneralBizUI

import FunctionPanel

import Export

import VipBiz



Column {

    id: root



    property ExportSuperResolutionOptionsViewModel viewModel: ExportSuperResolutionOptionsViewModel{}

    readonly property double rowHeight: 22

    readonly property real innerLineSpacing: 8

    readonly property real firstColumnWidth: LVFusionConfig.exportTableLabelWidth



    width: parent.width

    height: root.implicitHeight

    spacing: 8

    visible: root.viewModel.superResolutionVisible

    enabled: root.viewModel.superResolutionCheckable



    ExportTableRowItem {

        id: superResolutionItem

        property VipProperty vipProperty: VipProperty {

            identifier: vip.super_resolution

        }

        isVipFun: vipProperty.isVip

        isLimitFreeFunc: vipProperty.isLimitFree

        tableLabelFixWidth: firstColumnWidth * 2

        text: i18n.tr("pc_export_super_resolution")

        tipText: i18n.tr("pc_export_super_resolution_example")



        contentItem: Column {

            height: Math.max(implicitHeight, root.rowHeight)

            spacing: root.innerLineSpacing

            VESwitchButton {

                id: superResolutionCheckBtn

                anchors.right: parent.right

                // anchors.top: parent.top

                width: 36

                height: 16

                checkable: root.viewModel.superResolutionCheckable

                enabled: checkable

                checked: root.viewModel.superResolutionEnable

                disableIconColor: "#484848"

                disableBgColorOff: "#262628"

                onClicked: {

                    root.viewModel.setSuperResolutionEnable(checked)

                }

                Connections {

                    target: root.viewModel



                    function onSuperResolutionEnableChanged() {

                        superResolutionCheckBtn.checked = root.viewModel.superResolutionEnable

                    }

                }

            }

        }

    }

    //
