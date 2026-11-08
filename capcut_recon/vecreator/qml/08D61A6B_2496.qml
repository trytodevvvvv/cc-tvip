import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI



QUIShapeRectangle {

    id: root

    property real realHeight: collectionClipView.realContentHeight > 62 ? (collectionClipView.realContentHeight + businessSwitchBtn.height + 11) : itemHeight

    property real itemWidth: 62 

    property real itemHeight: 62 

    property real spacing: 16 

    property BackgroundStyleCategoryInfoViewModel categoryViewModel: null



    // Commercial switches

    CommercialFilterButton {

        id: businessSwitchBtn

        viewModel: categoryViewModel

        canShow: !loadingImage.visible



        anchors {

            top: root.top

            right: root.right            

        }

    }

  

    VECollectionView {

        id: collectionClipView

        baseViewModel: root.categoryViewModel

        emptyString: i18n.tr("pc_commercial_placeholder_background")  // When there is no material, the prompt words displayed



        anchors.left: parent.left

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        anchors.top: businessSwitchBtn.bottom

        anchors.topMargin: businessSwitchBtn.visible ? 11 : 0



        color: LVColor.Fill_Background_Level3

        clip: true

        itemWidth: root.itemWidth

        itemHeight: root.itemHeight

        itemColSpacing: root.spacing

        itemRowSpacing: root.spacing

        topMargin: 0

        interactive:false

        acceptMouseWheel:false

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

        init()

    }



    function init() {

        if(visible && categoryViewModel){

            categoryViewModel.getData()

        }

    }

}


