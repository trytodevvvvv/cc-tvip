import QtQuick

import GeneralBiz

import FusionUI

import GeneralBizUI



import VECreator



Item {

    id: root

    property alias colorViewModel: collectionClipView.baseViewModel

    property alias itemWidth: collectionClipView.itemWidth

    property alias itemHeight: collectionClipView.itemHeight

    property bool isNeedBrandColor: false



    height: contentHeight

    property alias contentHeight: collectionClipView.realContentHeight

    property alias verticalScrollBarWidth: collectionClipView.verticalScrollBarWidth



    VECollectionView {

        id: collectionClipView

        showHeaderWhenNoData: false

        anchors.fill: parent

        bottomMargin: -4

        color: LVColor.Clear

        contentTopMargin: 4

        contentBottomMargin: 12

        itemColSpacing: 4

        itemRowSpacing: 4

        verticalScrollBarWidth: 0

        Component.onCompleted: {

            if (baseViewModel) {

                baseViewModel.setIsNeedBrandColor(isNeedBrandColor)

                baseViewModel.collectionView = collectionClipView.collectionView

            }

        }

        onVisibleChanged: {

            if (visible && baseViewModel) {

                baseViewModel.getData()

            }

        }

    }

}


