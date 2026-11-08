import QtQuick

import FunctionPanel

import VECreator

import GeneralBiz



PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorShapeAnimationViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(editSettingView.shapeAnimationViewModel)

    }



    ShapeAnimationSettingSubView {

        id: editSettingView

        anchors.fill: parent

    }

}


