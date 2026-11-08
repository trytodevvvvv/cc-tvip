import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

import FeedFlow

import MaterialPanel

import PersonalPage

Item{

    id: root

    property CollectionPreviewPanel panelViewModel: CollectionPreviewPanel{}

    readonly property bool isLoading: panelViewModel.collectionLoading

    readonly property bool isLoadSuccess: panelViewModel.collectionLoadSuccess

    readonly property bool isLoadFail: panelViewModel.collectionLoadFail

    property bool isMultiLanguage: false



    PersonalPanelComponents.CardCategoryPanel {

        id: panel

        visible: isLoadSuccess

        flowGridRowSpacing: 27.25

        flowGridColumnSpacing: 24

        useGlobalRecyclePool: false

        itemComJson: '{"width":86,"height":86,"vmCategoryName":"ITEM_VIEW_MODEL","itemCategoryName":"PERSONAL_CARD_ITEM","qmlPath":"qrc:/GeneralBiz/personal_page/detail/material/collectionpreview/CollectionPreviewItem.qml"}'

        anchors.fill: parent

        paddingTop: isMultiLanguage ? 24 : 58

        paddingLeft: isMultiLanguage ? 24 : 48

        paddingRight: isMultiLanguage ? 24 : 48

        Component.onCompleted: {

            panelViewModel.componentCompleted(panel)

        }

    }



    onIsMultiLanguageChanged: {

        panelViewModel.isMultiLangPanel = root.isMultiLanguage

    }



    LoadTipPanel {

        id: loadingImage

        visible: isLoading || isLoadFail

        anchors.fill: parent

        loadingText: i18n.tr("pc_loading_2")

        rightBottomRadius: 8

        color: LVColor.Clear

        isLoading: root.isLoading

        onSignalRetry:{

            panelViewModel.loadColloction()

        }

    }

}


