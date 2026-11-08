import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI



Item {

    id: root

    property LoadMoreItemViewModel viewModel: null

    anchors.fill: parent

    onViewModelChanged: {

        nodataTxt.visible = Qt.binding(function() {

            return viewModel ? (!viewModel.hasMoreData && viewModel.noMoreTipsEnable) : false

        })

    }



    VETextButton{

        id:loadMoreBth

        type: VECType.VETextButton_secondary1

        anchors.centerIn: parent

        width: 188

        height: parent.height

        title: i18n.tr("pc_show_more_material")

        onClicked: {

            viewModel.loadMore()

        }

        mouseCursorShape:Qt.PointingHandCursor

        //visible: !nodataTxt.visible

        visible: viewModel ? viewModel.hasMoreData : false

    }

    Text {

        id:nodataTxt

        text: i18n.tr("pc_no_more")

        font: LVFont.ButtonSemibold11

        anchors.fill: parent

        enabled: false

        color: "white"

        visible:viewModel?!viewModel.hasMoreData:true

        horizontalAlignment: Text.AlignHCenter

    }

}


