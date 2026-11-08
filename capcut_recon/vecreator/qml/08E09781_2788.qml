import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI



QUIShapeRectangle {

    id: root

    anchors.fill: parent



    property TextEditFlowerSettingSubViewModel baseViewModel

    property TextEditFlowerCategoryInfoViewModel categoryViewModel: baseViewModel ? baseViewModel.category : null





    // Commercial switches

    CommercialFilterButton {

        id: businessSwitchBtn

        visible: !root.categoryViewModel.useThirdTabUI()

        viewModel: categoryViewModel

        canShow: !loadingImage.visible

        anchors {

            top: root.top

            right: root.right

            topMargin: businessSwitchBtn.visible ? 12 : 0

            rightMargin: 12

        }

    }



    TextFlowerThirdTabList {

        visible: root.categoryViewModel.useThirdTabUI()

        baseViewModel: root.baseViewModel

        anchors.fill: parent

    }



    VECollectionView {

        id: collectionClipView

        visible: !root.categoryViewModel.useThirdTabUI()

        baseViewModel: root.categoryViewModel

        defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/searchnodata_text.svg"   // The empty state diagram displayed when there is no material



        anchors.left: parent.left

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        anchors.top: businessSwitchBtn.bottom

        anchors.topMargin: 6

        rightMargin: 12



        color: LVColor.Black1

        clip: true

        itemWidth: 62

        itemHeight: 62

        itemColSpacing: 16

        itemRowSpacing: 16

        topMargin: 6



        onBaseViewModelChanged: {

            if (baseViewModel) {

                baseViewModel.collectionView = collectionClipView.collectionView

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



    onVisibleChanged: {

        if (visible) {

            categoryViewModel.getData()

        }

    }



    onCategoryViewModelChanged: {

        init()

    }



    function init() {

        if(visible && categoryViewModel) {

            categoryViewModel.qmlInit()

            categoryViewModel.getData()

        }

    }

}


