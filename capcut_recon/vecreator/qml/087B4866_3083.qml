import QtQuick

import GeneralBiz

import MaterialPanel

import VECreator

import Qt5Compat.GraphicalEffects



Rectangle {

    id: root

    

    // TODO: Hss, abstract BasePanelControl, loading common business components on demand

    property EffectBasePanelControl panelControl: null

    property real itemWidth: 86

    property real itemHeight: 86

    property bool needShowSectionHeader: true

    property alias sectionHeaderHeight: singleCategoryPanel.sectionHeaderHeight

    property alias rowlineSpacing: singleCategoryPanel.rowlineSpacing

    property alias needShowCopyRightItem: singleCategoryPanel.needShowCopyRightItem

    property alias extraBottomMargin: singleCategoryPanel.extraBottomMargin

    

    //background

    property alias loadTipTopMarginAdjust: singleCategoryPanel.loadTipTopMarginAdjust

    property bool newLoadTipPanel: false

    property string defaultNoDataIconPath: newLoadTipPanel ? "qrc:/MaterialPanel/resource/Base/collection_empty_icon.svg" : "qrc:/MaterialPanel/resource/Base/searchnodata_empty.svg"

    property string unLoginPanelText:""

    property string unLoginTipText:""

    property string linkText: ""

    property string preLinkText: i18n.tr("pc_materiallib_no_results")

    property bool isIgnoreLogin: true

    

    signal scrollToTab(var tabKey)

    signal signalLogin()

    signal signalJumpLink()

    color: "#1B1B1C"

    clip: true

    radius:8





    

    // TODO: Hss, load on demand + classification to connect interaction

    /*MultiCategoryPanel {

        id: multiCategoryPanel

        anchors.fill: parent

        visible: !singleCategoryPanel.visible



        panelControl: root.panelControl

        itemWidth: root.itemWidth

        itemHeight: root.itemHeight

        defaultNoDataIconPath: root.defaultNoDataIconPath



        onScrollToTab: (tabKey) => {

            root.scrollToTab(tabKey)

        }

    }*/



    SingleCategoryPanel {

        id: singleCategoryPanel

        anchors.fill: parent

        visible: true //!root.panelControl.enaleMultiCategoryUX()

        

        panelControl: root.panelControl

        itemWidth: root.itemWidth

        itemHeight: root.itemHeight

        defaultNoDataIconPath: root.defaultNoDataIconPath

        needShowSectionHeader: root.needShowSectionHeader



        newLoadTipPanel: root.newLoadTipPanel

        unLoginPanelText: root.unLoginPanelText

        unLoginTipText: root.unLoginTipText

        linkText: root.linkText

        preLinkText: root.preLinkText

        isIgnoreLogin: root.isIgnoreLogin



        onScrollToTab: (tabKey) => {

            root.scrollToTab(tabKey)

        }

        onSignalLogin:{

            root.signalLogin()

        }

        onSignalJumpLink :{

            root.signalJumpLink()

        }

    }





        

    layer.enabled:true

    layer.effect: OpacityMask {

        maskSource: Rectangle {

            width:root.width

            height:root.height

            anchors.centerIn:root

            radius:8

        }

    }

        

    





}


