import QtQuick

import GeneralBiz

import GeneralBizUI

import FusionUI



import FunctionPanel

import Export

Item {

    id: root



    property ExportWatermarkSelectorViewModel viewModel: ExportWatermarkSelectorViewModel{}



    property var comboxWidth : 181

    visible: !CAPCUT && root.viewModel.watermarkEnable



    onVisibleChanged: {

        if (root.visible) {

            root.viewModel.trackingVipFunctionDetails("entrance_show")

        }

    }



    PanelLabel {

        id: labal_text



        anchors {

            left: parent.left

            verticalCenter: parent.verticalCenter

        }

        height: parent.height

        implicitWidth: 46



        text: root.viewModel.watermarkName

        useImplicitWidth: CAPCUT ? true : false

        textColor: LVColor.Text_Primary

        textFont: LVFont.ButtonRegular11

        showQuestionIcon: root.viewModel.watermarkType === WatermarkType.WatermarkAigc

        questionTip: i18n.tr("pc_watermark_info")

    }

    

    VEComboBox {

        id: combox

        Accessible.name: "WatermarkSelector"



        anchors {

            right: parent.right

            top: parent.top

            topMargin: 16

            rightMargin: 4

        }

        width: root.comboxWidth

        height: 22

    

        displayHAlignment: Qt.AlignHCenter

        textFont: LVFont.ButtonSemibold11

        items: root.viewModel.selectList ?? []

        popupTextColor: LVColor.Text_Primary

        popupTextDisableColor: LVColor.Black5



        popupSeparatorIndex:  {

            if (root.viewModel.watermarkType === WatermarkType.WatermarkBrand) {

                return 1

            }



            return -1

        }

        onPopupVisibleChanged: {

            if (combox.popupVisible) {

                root.viewModel.trackingVipFunctionDetails("entrance_click")

                root.viewModel.trackingVipFunctionDetails("show")

            }

        }

        selectedIndex: root.viewModel.getDefaultSelectedIndex() ?? 0

        vipIdentifierItems: root.viewModel.identifierList ?? []

        showImage: root.viewModel.watermarkType === WatermarkType.WatermarkBrand



        Component.onCompleted: {

            root.viewModel.setSelectedIndex(selectedIndex)

        }



        onSelectIndexChanged: {

            root.viewModel.setSelectedIndex(selectedIndex)

        }



        Text {

            Accessible.description: "WatermarkSelector"

        }

    }



    Rectangle {

        id: bottom_line

        anchors {

            left: parent.left

            right: parent.right

            bottom: parent.bottom

        }

        color: LVColor.White0A

        height: 1

    }



    function updateComboxSelectedIndex(index) {

        combox.setSelectedIndex(index)

    }



    onViewModelChanged: {

        root.viewModel.currentSelectedIndexChanged.connect(updateComboxSelectedIndex)

    }

}


