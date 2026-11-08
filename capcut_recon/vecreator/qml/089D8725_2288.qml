import QtQuick

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator



import FusionUI

// Create a new text list UI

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

            baseViewModel.viewDidLoad()

        }

    }



    VECollectionView {

        id: collectionClipView

        objectName: "collectionClipView"

        baseViewModel: root.baseViewModel

        anchors.fill: parent

        topMargin: noGridHeader? 4 : 16

        leftMargin: 12

        rightMargin: 12

        bottomMargin: 16

        color: LVColor.Clear

        contentTopMargin: 8

        contentBottomMargin: 12

        itemColSpacing: 16

        itemRowSpacing: 30

        itemHeight: 86

        itemWidth: 86



        showNoDataInNoBusinessType: noGridHeader // Show no Data in new mode

        emptyString: i18n.tr("pc_materiallib_mine_presets_none")

        defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/presets_empty_icon.svg"

        defaultNoDataIconWidth: 48

        defaultNoDataIconHeight: 48

        defaultNoDataTextTopMargin: root.noGridHeader? 4: 16

        isNewMediaCaptionOpt: true



        onVisibleChanged: {

            if (visible && baseViewModel) {

                baseViewModel.getTabData()

                baseViewModel.trackingEntranceAction()

            }

        }

    }



    NewLoadTipPanel {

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


