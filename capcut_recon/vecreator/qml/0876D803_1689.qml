import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import account_service

import GeneralBizUI



// Vector grid panel



Item {

    id: root

    anchors.fill: parent



    property TCVectorStickerGridViewModel viewModel: TCVectorStickerGridViewModel{

        Component.onCompleted: {

            console.log("wbl")

            if (root.viewModel != null) {

                gridview.baseViewModel = root.viewModel

                root.viewModel.collectionView = gridview.collectionView

            }

        }

    }



    onViewModelChanged: {

        console.log("wbl2")

        if (root.viewModel != null) {

            gridview.viewModel = root.viewModel

            root.viewModel.collectionView = gridview.collectionView

            root.viewModel.viewDidLoad();

        }

    }



    onVisibleChanged: {

        viewModel.unSelectItems();

    }



    property bool dropAreaEnabled: true

    property real verticalMargin: 0

    property real horizontalMargin: 0



    VECollectionView {

        id: gridview

        baseViewModel: root.viewModel

        anchors.top: parent.top

        anchors.topMargin: 0

        anchors.left: parent.left

        anchors.leftMargin: 12

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        anchors.bottomMargin: 15

        cacheBuffer: 10

        alwaysKeepItems: true

        color: LVColor.Black1_BG_Level3

        itemColSpacing: 16

        itemRowSpacing: 30

        itemWidth: 86

        itemHeight: 86

        visible: true

        interactive: false

        enableChangeInteractive: false

    }

}


