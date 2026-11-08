import QtQuick

import QtQuick.Shapes

import FusionUI

import TimeLine



import VECreator



MainTimeLineTrackBase {

    id: root



    viewModel: MainTimeLineMainTrackViewModel{}

    Component.onCompleted: {

        viewModel.setInnerTrackHeaderView(innerHeader);

        viewModel.componentCompleted();

    }



    MainTimeLineMainTrackInnerHeader {

        id: innerHeader

        viewModel: root.viewModel

    }

}


