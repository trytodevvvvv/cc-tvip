import QtQuick

import FusionUI

import MaterialPanel



LVCommonCollectionPanel {

    id: root



    required property AIFontPanelViewModel viewModel



    panelControl: viewModel.getCollectionControl()

    itemWidth: 86

    itemHeight: 86

    itemSpacing: 12

    rowlineSpacing: 8

    needShowSectionHeader: false

    enableMultiSelect: false

    useCache: false

    preLinkText: i18n.tr("No AI fonts yet")

    collectionViewTopMargin: refreshButton.visible ? 32 : 0



    MaterialIconButton {

        id: refreshButton



        anchors {

            top: parent.top

            topMargin: 8

            right: parent.right

            rightMargin: 12

        }

        z: 1

        visible: root.viewModel.canManualRefresh

        iconUrl: "qrc:/MaterialPanel/resource/Base/panel_refresh.svg"

        iconImageSize: 16

        hoveredBgColor: LVColor.Transparency_White_012

        onClicked: root.viewModel.manualRefresh()

    }



    onVisibleChanged: {

        if (visible) {

            viewModel.aboutToShow()

        }

    }



    Component.onCompleted: {

        if (visible) {

            viewModel.aboutToShow()

        }

    }

}


