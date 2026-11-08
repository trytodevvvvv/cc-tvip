import FusionUI

import FunctionPanel

import RoughCut

import VECreator



QUIShapeRectangle {

    id: root



    property RoughCutSettingsViewViewModel viewModel: RoughCutSettingsViewViewModel{}



    anchors.fill: parent

    color: LVColor.Black1

    radius: 8

    clip: true



    // Handle TabView switch here

    // In theory, there should be only one TabView, and other data should be assembled within the TabView.

    // However, now only TabBar is encapsulated on the terminal, and TabView will be considered for migration optimization in the future.

    TextTabView {

        id : textPanel

        anchors.fill: parent

        viewModel: root.viewModel.textTabViewModel

    }



    // ... Handle non-TabView switching here

}


