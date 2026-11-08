simport QtQuick

import Qt5Compat.GraphicalEffects

import GeneralBiz

import MaterialPanel

import GeneralBizUI



import VECreator



import FusionUI

Rectangle {

    id: root



    property EnterpriseMediaGridViewModel mediaGridViewModel: null

    property bool mediaCapitalOpt: false

    color: LVColor.Clear



    onMediaGridViewModelChanged: {

        gridview.baseViewModel = mediaGridViewModel

        if (null !== gridview.baseViewModel) {

            gridview.baseViewModel.collectionView = gridview.collectionView

            gridview.baseViewModel.refreshView()

        }

    }



    function clearAllSelected() {

        if (null !== mediaGridViewModel) {

            mediaGridViewModel.clearAllSelected()

        }

    }



    VECollectionView {

        anchors.topMargin: root.mediaCapitalOpt ? 4 : undefined

        clip:true

        id: gridview

        baseViewModel: null

        anchors.fill: parent

        topMargin: root.mediaCapitalOpt ? 8 : undefined

        leftMargin: 12

        rightMargin: 12

        bottomMargin: 15

        cacheBuffer: 10

        alwaysKeepItems: true

        color: LVColor.Clear

        itemColSpacing: 16

        itemRowSpacing: 16

        itemWidth: 120

        itemHeight: 98

        visible: baseViewModel ? baseViewModel.loadStatus === VECollectionControlViewModel.LoadSuccess : false

        interactive: false

        enableChangeInteractive: false

        defaultNoDataIconPath : root.mediaCapitalOpt ? "qrc:/MaterialPanel/resource/Base/media_common_empty_icon.svg" : "qrc:/MaterialPanel/resource/Base/searchnodata_media.svg"

        emptyString: root.mediaCapitalOpt ? i18n.tr("pc_materiallib_no_results") : i18n.tr("pc_commercial_placeholder_material_package")  // 
