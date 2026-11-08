import QtQuick

import GeneralBiz

import FeedFlow

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator



Item {

    id: root

    anchors.fill: parent

    property TemplateSearchCategoryViewModel baseViewModel



    property var searchKeyword: ""

    property var defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/searchnodata_text.svg"

    property var defaultNoDataIconWidth : 156

    property var defaultNoDataIconHeight : 82

    property real maxCountShowWord: 9



    Component.onCompleted: {

        if(baseViewModel) {

            baseViewModel.collectionView = collectionClipView.collectionView

            baseViewModel.viewDidLoad()

        }

    }



    onBaseViewModelChanged: {

        if(baseViewModel){

            baseViewModel.collectionView = collectionClipView.collectionView

            baseViewModel.viewDidLoad()

        }

    }



    VECollectionView {

        id: collectionClipView

        objectName: "collectionClipView"

        baseViewModel: root.baseViewModel

        anchors.fill: parent

        layout: QUICollectionView.Layout_Waterfall

        topMargin: 0

        bottomMargin: 16

        color: LVColor.Clear // LVColor.Black1_BG_Level3

        contentTopMargin: 0

        contentBottomMargin: 16

        itemColSpacing: FeedFlowUtils.templateArchOptEnabled ? 8 : 16

        itemRowSpacing: FeedFlowUtils.templateArchOptEnabled ? 40 : 32

        minItemWidth: baseViewModel.itemWidth

        itemWidth: baseViewModel.itemWidth

        itemHeight: baseViewModel.itemHeight

        maxColumnCount: FeedFlowUtils.templateArchOptEnabled ? FeedFlowUtils.templateArchOptMaxColumnCount : undefined

        fillItemSize: FeedFlowUtils.templateArchOptEnabled

        header: RedeemCodeCard {

            id: redeemCodeCard

            anchors.fill: parent

            anchors.rightMargin: 24

            // viewModel: root.baseViewModel.viewControl

        }

        headerHeight: 74 // redeemCodeCard.height



        Connections {

            target: baseViewModel

            onSearchKeywordChanged: {

                collectionClipView.headerVisible = FeedFlowUtils.checkHintSearchCustomNativeCardItem(baseViewModel.searchKeyword)

            }

        }

    }



    Item {

        id: noDataPage

        anchors.fill: parent

        visible: baseViewModel.loadStatus === VEEffectCollectionViewModel.LoadNoData



        FeedFlowEmptyPage {

            textTipText: i18n.tr("pc_no_relevant_search_results")

            textTipFont: LVFont.H6Headline14

            textTipColor: LVColor.Text_Primary

            textTipTopMargin: 16

            smallTipTextText: i18n.tr("pc_0_related") +"\
