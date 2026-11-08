import QtQuick

import QtQuick.Controls

import FusionUI

import Agent



Rectangle {

    id: root



    property QuickEditViewModel viewModel: null



    width: 28

    height: 22

    radius: 4

    visible: viewModel ? viewModel.featureEnabled : false



    readonly property int entryState: viewModel ? viewModel.entryState : 0



    color: {

        if (!viewModel || !viewModel.featureEnabled) return LVColor.Clear

        if (entryState === QuickEditDef.PANEL_OPEN) return LVColor.Brand_Primary_Default

        if (mouseArea.containsMouse) return LVColor.Alpha8W_White_008

        return LVColor.Clear

    }



    enabled: viewModel && viewModel.featureEnabled && entryState !== QuickEditDef.DISABLED

    opacity: enabled ? 1.0 : 0.4



    LVToolTip {

        text: i18n.tr("pc_edit_agent_quick_edit_entry_tip")

        visible: mouseArea.containsMouse

    }



    Image {

        id: icon

        anchors.centerIn: parent

        width: 16

        height: 16

        source: entryState === QuickEditDef.LOADING

                ? "qrc:/Agent/resources/loading.webp"

                : "qrc:/Agent/resources/entry.svg"

        sourceSize.width: 32

        sourceSize.height: 32

        fillMode: Image.PreserveAspectFit

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true

        cursorShape: parent.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: if (root.viewModel) root.viewModel.onEntryClicked()

    }

}


