Uimport QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel



LVMenu {

    id: root



    property var viewModel: null



    modal: true



    LVMenuItem {

        text: i18n.tr("pc_delete")

        enabled: root.viewModel !== null

        onTriggered: root.viewModel.requestDelete()

    }

}


