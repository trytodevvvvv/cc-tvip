import QtQuick

import FunctionPanel

import VECreator

import GeneralBiz



PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorStickerAnimationViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(animationSettingView.stickerAnimationViewModel)

    }



    useInternalFlickable: true



    StickerAnimationSettingSubView {

        id: animationSettingView



        anchors.fill: parent

    }

}


