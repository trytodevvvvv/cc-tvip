import QtQuick

import FunctionPanel



Column {

    id: root

    spacing: 16

    property TextMaskSettingViewModel viewModel

    

    TextMaskEditArea {

        id: editArea

        width: parent.width

        viewModel: root.viewModel

    }

            

    TextMaskFontItem {

        id: fontItem

        width: parent.width

        viewModel: root.viewModel

    }



    TextMaskSpaceItem {

        id: spaceItem

        width: parent.width

        height: 22

        viewModel: root.viewModel

    }

    

    TextMaskAlignItem {

        id: alignItem

        width: parent.width

        height: 22

        viewModel: root.viewModel

    }

}


