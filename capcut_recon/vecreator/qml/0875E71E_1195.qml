import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

QUIShapeRectangle {

    id: root

    property alias itemWidth: gridView.itemWidth

    property alias itemHeight: gridView.itemHeight

    property MusicBaseResourcePanelViewModel viewModel: null

    property var panelid: null

    property bool hideHeaderWhenNoData: false

    property alias showHeaderWhenNoData: gridView.showHeaderWhenNoData



    property alias footerHeight: gridView.footerHeight

    property alias footer: gridView.footer

    property alias loadingPanelTopMargin : gridView.loadingPanelTopMargin

    property alias isNewMediaCaptionOpt: gridView.isNewMediaCaptionOpt

    property alias topMargin: gridView.topMargin

    property alias contentTopMargin: gridView.contentTopMargin

    signal signalRetry()



    CategoryInfoView {

        id: gridView

        anchors.fill: parent

        baseViewModel: viewModel

        panelID: root.panelid

        autoLoadPanel: false

        enableChangeInteractive: false

        defaultNoDataIconPath : "qrc:/MaterialPanel/resource/Base/searchnodata_sound.svg"

    }

}


