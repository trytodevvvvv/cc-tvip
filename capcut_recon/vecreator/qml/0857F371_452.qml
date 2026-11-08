import QtQuick

import QtQuick.Shapes

import FusionUI

import TimeLine



import VECreator



Rectangle {

    id: root



    property TemplateCreatorTimelineTrackViewModel viewModel: TemplateCreatorTimelineTrackViewModel{}



    x: viewModel.x

    y: viewModel.y

    width: viewModel.width

    height: viewModel.height

    color: viewModel.trackHighlightColor



    Component.onCompleted: {

        viewModel.componentCompleted();

    }

}


