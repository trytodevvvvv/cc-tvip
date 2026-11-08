import QtQuick

import FunctionPanel

import VECreator

import GeneralBiz



PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorShapeBaseViewModel{}



    Component.onCompleted: {

        viewModel.addSubViewModel(editSettingView.baseViewModel)

    }



    FundamentalShapeEditSubView {

        id: editSettingView

        anchors.fill: parent

    }

}




