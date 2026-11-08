import QtQuick

import QtQuick.Shapes

import FusionUI

import TimeLine



import VECreator



Rectangle {

    id: root



    property RoughCutTimelineTrackViewModel viewModel: RoughCutTimelineTrackViewModel{}



    x: viewModel.x

    y: viewModel.y

    width: viewModel.width

    height: viewModel.height

    color: viewModel.trackHighlightColor



    Component.onCompleted: {

        viewModel.componentCompleted();

    }

    

    MouseArea {

        id: contentArea

        anchors.fill: parent

        

        propagateComposedEvents: true

        

        onPressed: (mouse) => {

            console.log("RoughCutTrack, contentArea, onPressed, mouse", mouse)

            mouse.accepted = false

        }

    }

}


