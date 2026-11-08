?import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import account_service

import GeneralBizUI



// Each item in vector material



ResourceInfoView {

    id: root

    property TCVectorStickerInfoViewModel viewModel: null

    baseViewModel: viewModel

    property bool selected: baseViewModel ? baseViewModel.selected : false

    color: LVColor.Black0

    width: 86

    height: 86

    radius: 8

    contentView: Item {

        anchors.fill: parent

        antialiasing: true

        Image {

            id: vectorCover

            anchors.centerIn: parent

            width: 41

            height: 41

            source: viewModel ? viewModel.image : ""

            smooth:true

            mipmap: true

            antialiasing: true

        }

        Item {

            id:titleItem

            width: parent.width

            height:14



            anchors {

                top: parent.bottom

                topMargin: 4

            }

            // File name below

            Text {

                id: titleLabel

                text: viewModel !== null ? viewModel.title : ""

                visible: true

                color: LVColor.Text_Tertiary

                font: LVFont.OverlineRegular10

                elide: Text.ElideMiddle

                layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? visible : true



                horizontalAlignment: Text.AlignHCenter

                width:parent.width

            }

        }

    }

}














