import QtQuick

import GeneralBiz

import MaterialPanel

import VECreator



Item {

    id: root

    property alias panelID: categoryView.panelID

    property alias itemWidth: categoryView.itemWidth

    property alias itemHeight: categoryView.itemHeight

    property alias showHeaderWhenNoData: categoryView.showHeaderWhenNoData

    property alias baseViewModel: categoryView.baseViewModel

    property alias topMargin: categoryView.topMargin

    property alias contentTopMargin: categoryView.contentTopMargin

    property var tabControlViewModel



    CategoryInfoView {

        id: categoryView

        anchors.fill: parent

        visible: true

    }

}


