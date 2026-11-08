import QtQuick

import QtQuick.Shapes

import FusionUI

import TimeLine



import VECreator



Rectangle {

    id: root

    property TemplatePublishTimelineTrackViewModel viewModel: TemplatePublishTimelineTrackViewModel{}



    x: viewModel.x

    y: viewModel.y

    width: viewModel.width

    height: viewModel.height

    color: viewModel.trackBgColor



    Component.onCompleted: {

        viewModel.componentCompleted();

    }

    onXChanged: {

        console.log("track_viewModel:",viewModel,"x:",x,"y:",y,"width:",width,"height:",height)

    }

    onYChanged: {

        console.log("track_viewModel:",viewModel,"x:",x,"y:",y,"width:",width,"height:",height)

    }

    onWidthChanged: {

        console.log("track_viewModel:",viewModel,"x:",x,"y:",y,"width:",width,"height:",height)

    }

    onHeightChanged: {

        console.log("track_viewModel:",viewModel,"x:",x,"y:",y,"width:",width,"height:",height)

    }

}


