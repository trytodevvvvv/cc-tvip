import QtQuick

import FunctionPanel

import VECreator

import GeneralBiz



PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorStickerBasicViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(stickerEditSettingView.viewModel)

    }



    useInternalFlickable: true



    StickerEditSettingSubView {

        id: stickerEditSettingView



        anchors.fill: parent

    }

}


