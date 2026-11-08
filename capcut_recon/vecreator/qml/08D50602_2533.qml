import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import GeneralBizUI



import VECreator



Item {

    id: root

    property real margin: 12

    property real rowHeight: 22

    property color headerTextColor : LVColor.Text_Primary

    property color contentTextColor : LVColor.White00

    anchors {

        top: parent.top

        topMargin:margin

        left: parent.left

        leftMargin: root.margin

        right: parent.right

        rightMargin: root.margin

    }

    property VideoAiAvatarMaskSettingViewModel viewModel: VideoAiAvatarMaskSettingViewModel {}



    width: parent.width

    height: maskingContainer.height



    QUIShapeRectangle {

        id: maskingContainer

        anchors.topMargin: margin

        

        width: parent.width

        height: gridView.realContentHeight + 30

        VECollectionView {

            interactive: false

            acceptMouseWheel: false

            id: gridView

            anchors.fill: parent



            baseViewModel: root.viewModel

            color: LVColor.Fill_Background_Level3

            clip: true

            itemWidth: 62.45

            itemHeight: 83

            itemRowSpacing: 32

            itemColSpacing: 16

            enableChangeInteractive: false



            Component.onCompleted: {

                if (baseViewModel) {

                    baseViewModel.collectionView = gridView.collectionView

                }

            }



            onVisibleChanged: {

                if (visible) {

                    viewModel.movingSelectedItemToVisualArea()

                }

            }

        }



        LoadTipPanel {

            id: loadingImage

            anchors.fill: parent

            anchors.topMargin: 36

            visible: viewModel && (viewModel.loadStatus === VEEffectCollectionViewModel.Loading || viewModel.loadStatus === VEEffectCollectionViewModel.LoadError)

            isLoading: viewModel && viewModel.loadStatus === VEEffectCollectionViewModel.Loading



            anchors.centerIn: parent

            onSignalRetry: {

                maskingContainer.init()

            }

        }



        onVisibleChanged: {

            maskingContainer.init()

        }



        function init() {

            if(visible && viewModel){

                viewModel.getTabData()

            }

        }

    }

}


