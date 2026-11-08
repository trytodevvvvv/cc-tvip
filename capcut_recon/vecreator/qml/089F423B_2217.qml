import QtQuick

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator



import FusionUI

Item {

    id: root



    property string panelID: ""

    property alias itemWidth: collectionClipView.itemWidth

    property alias itemHeight: collectionClipView.itemHeight

    property alias showHeaderWhenNoData: collectionClipView.showHeaderWhenNoData

    property VEEffectCollectionViewModel baseViewModel: null

    property bool noGridHeader: false



    onBaseViewModelChanged: {

        if(baseViewModel) {

            baseViewModel.collectionView = collectionClipView.collectionView

            baseViewModel.panel = panelID

        }

    }



    VECollectionView {

        id: collectionClipView

        objectName: "collectionClipView"

        baseViewModel: root.baseViewModel

        anchors.fill: parent

        topMargin: noGridHeader ? 0 : 16

        leftMargin: noGridHeader ? 12 : 11

        rightMargin: noGridHeader ? 12 : 11

        bottomMargin: noGridHeader ? 12 : 16

        color: LVColor.Clear

        contentTopMargin: noGridHeader ? 0 : 4

        contentBottomMargin: noGridHeader ? 0 : 14

        itemColSpacing: 16

        itemRowSpacing: 32

        itemHeight: 89

        itemWidth: 86

        showNoDataInNoBusinessType: noGridHeader // Show no Data in new mode

        emptyString: i18n.tr("pc_materiallib_mine_presets_none")

        defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/presets_empty_icon.svg"

        defaultNoDataIconWidth: 48

        defaultNoDataIconHeight: 48

        defaultNoDataTextTopMargin: root.noGridHeader? 4: 16

        onVisibleChanged: {

            if (visible && baseViewModel) {

                baseViewModel.getTabData()

            }

        }

    }



    LoadTipPanel {

        id: loadingImage

        anchors.fill: parent

        rightBottomRadius: 8

        visible: baseViewModel.loadStatus === VEEffectCollectionViewModel.Loading || baseViewModel.loadStatus === VEEffectCollectionViewModel.LoadError

        isLoading: baseViewModel.loadStatus === VEEffectCollectionViewModel.Loading

        onSignalRetry: {

            baseViewModel.getTabData()

        }

    }

}


