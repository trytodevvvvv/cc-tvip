import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

import GeneralBizUI



Rectangle {

    id: root

    property bool __focusable: true

    Accessible.name: VEQmlHelper.GetResourcesPanelIDName("" ,this) + viewModel !== null ? viewModel.title : ""

    radius: 4

    color: LVColor.Clear



    property VETreeCellViewModel viewModel: null

    // property ToolTip toolTip: null [UNUSED]

    // property bool showTooltip: viewModel ? viewModel.showTooltips : false [UNUSED]



    anchors {

        top: parent ? parent.top : undefined

        bottom: parent ? parent.bottom : undefined

        left: parent ? parent.left : undefined

        leftMargin: 12

        right: parent ? parent.right : undefined

        rightMargin: 12

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent



        onClicked: {

            if (viewModel) {

                viewModel.cellTextClicked()

            }

        }



        LVToolTip {

            anchors.fill: parent

            visible: cellTitleLabel.truncated

            text: cellTitleLabel.text

        }

    }



    Text {

        id: cellTitleLabel

        Accessible.name: "VETreeSubCellItem:" + (viewModel !== null ? viewModel.title : "")

        Accessible.description: "VETreeSubCellItem:" + (viewModel !== null ? viewModel.title : "")

        font: LVFont.SubtitleRegular12

        color: viewModel !== null ? (viewModel.selected ? LVColor.Brand_Primary_Default : LVColor.Text_Primary) : LVColor.Clear

        verticalAlignment: Text.AlignVCenter

        text: viewModel !== null ? viewModel.title : ""

        minimumPixelSize: 9

        maximumLineCount: 1

        textFormat: Text.PlainText

        elide: Text.ElideRight

        anchors {

            top: parent ? parent.top : undefined

            topMargin: (root.height - cellTitleLabel.height) / 2

            left: parent ? parent.left : undefined

            leftMargin: 16

            right: parent ? parent.right : undefined

        }

    }

}


