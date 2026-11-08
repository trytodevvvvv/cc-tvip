Mimport QtQuick

import TimeLine



import VECreator

import FusionUI

Item {

    id: root

    visible: true

    property TrackResultSegmentViewModel viewModel: nil

    

    // The overall view of the tracking line is divided into two levels

    // 1. Draw all trace lines on a single segment

    // 2. Draw a single tracking line for segment

    Repeater {

        model: viewModel

        Repeater {

            model: TrackResultSegmentLineModel

            Rectangle {

                x: TrackResultLineVisible ? TrackResultLineStartX * root.width : 0

                y: 0

                width: TrackResultLineVisible ? TrackResultLineLength * root.width : 0

                height: 2

                color: LVColor.State_Warning_Default

                visible: TrackResultLineVisible

            }

        }

    }

}


