import QtQuick

import Export



Item {

    id: root

    height: root.viewModel.contentHeight

    property ExportRightPanelViewModel viewModel: ExportRightPanelViewModel{}

    // viewModel 
