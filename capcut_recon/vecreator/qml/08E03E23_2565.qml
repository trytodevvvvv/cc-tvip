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



    property TextEditBubbleSettingSubViewModel baseViewModel

    property TextBubbleCategoryInfoViewModel categoryViewModel: baseViewModel ? baseViewModel.category : null



    // Commercial switches

    CommercialFilterButton {

        id: businessSwitchBtn

        property bool __focusable: visible

        viewModel: categoryViewModel

        canShow: !loadingImage.visible



        anchors {

            top: root.top

            right: root.right

            topMargin: businessSwitchBtn.visible ? 12 : 0

            rightMargin: 12

        }

    }



    VECollectionView {

        id: collectionClipView

        baseViewModel: root.categoryViewModel

        emptyString: i18n.tr("pc_commercial_placeholder_bubble")  // When there is no material, the prompt words displayed

        defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/searchnodata_bubble.svg"  // The empty state diagram displayed when there is no material

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        anchors.top: businessSwitchBtn.bottom

        anchors.topMargin: 6

        rightMargin: 12



        color: LVColor.Fill_Background_Level3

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

        anchors.centerIn: parent

        onSignalRetry: {

            init()

        }

    }



    onCategoryViewModelChanged: {

        init()

    }



    function init() {

        if(visible && categoryViewModel) {

            categoryViewModel.getData()

        }

    }

}


