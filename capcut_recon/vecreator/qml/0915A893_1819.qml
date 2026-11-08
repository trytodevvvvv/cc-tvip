import QtQuick

import FusionUI

import GeneralBizUI

import FunctionPanel

import Export

import VipBiz



ExportTableRowItem {

    id: root



    property ExportWatermarkOptionsViewModel viewModel: ExportWatermarkOptionsViewModel{} 

    readonly property real innerLineSpacing: 8

    readonly property real firstColumnWidth: LVFusionConfig.exportTableLabelWidth



    vipIdentifier: root.viewModel.agentHubExport ? vip.ailibrary_removewatermark_pc : vip.editor_removewatermark_pc

    text: i18n.tr("mob_free_watermark_remove_export_option")

    visible: root.viewModel.isRemoveWatermarkEnable

    tableLabelFixWidth: firstColumnWidth * 2



    onVisibleChanged: {

        if(visible) {

            viewModel.trackingVipFunctionDetails("entrance_show")

            viewModel.trackingVipFunctionDetails("show")

        }

    }



    contentItem: Column {

        height: Math.max(root.implicitHeight, root.rowHeight)

        spacing: root.innerLineSpacing

        VESwitchButton {

            id: checkBtn

            anchors.right: parent.right

            width: 36

            height: 16

            enabled: true

            checked: root.viewModel.watermarkHidden

            disableIconColor: "#484848"

            disableBgColorOff: "#262628"

            onClicked: {

                root.viewModel.watermarkHidden = checked

                checked = root.viewModel.watermarkHidden

                viewModel.trackingVipFunctionDetails("entrance_click")

                viewModel.trackingVipFunctionDetails("click")

            }

            Connections {

                target: root.viewModel



                function onWatermarkHiddenChanged() {

                    checkBtn.checked = root.viewModel.watermarkHidden

                }

            }

        }

    }

}


