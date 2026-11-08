import QtQuick

import QtQuick.Controls

import QtQuick.Layouts



import GeneralBizUI



import GeneralBiz

import FusionUI

import MaterialPanel

import VECreator



QUIShapeRectangle {

    id: root

    //anchors.fill: parent

    readonly property real contentMargin: 16

    property CaptionAnimationCategoryViewModel categoryViewModel: null



    VECollectionView {

        id: collectionView

        baseViewModel: root.categoryViewModel

        defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/searchnodata_text.svg"   // The empty state diagram displayed when there is no material



        anchors.fill: parent



        color: LVColor.Clear

        clip: true

        itemWidth: 62

        itemHeight: 62

        itemColSpacing: root.contentMargin

        itemRowSpacing: root.contentMargin

        leftMargin: root.contentMargin

        rightMargin: root.contentMargin

        contentTopMargin: root.contentMargin

        contentBottomMargin: root.contentMargin



        onBaseViewModelChanged: {

            if (baseViewModel) {

               baseViewModel.collectionView = collectionView.collectionView

            }

        }



        onVisibleChanged: {

            if (visible) {

                categoryViewModel.movingSelectedItemToVisualArea()

            }

        }

    }



    LoadTipPanel {

        id: loadingImage

        anchors.fill: parent

        visible: categoryViewModel && (categoryViewModel.loadStatus === VEEffectCollectionViewModel.Loading || categoryViewModel.loadStatus === VEEffectCollectionViewModel.LoadError)

        isLoading: categoryViewModel && categoryViewModel.loadStatus === VEEffectCollectionViewModel.Loading

        onSignalRetry: {

            init()

        }

    }



    onCategoryViewModelChanged: {

        init()

    }



    function init() {

        if(visible && categoryViewModel) {

            console.log("init data")

            categoryViewModel.getData()

        }

    }

}




