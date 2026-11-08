import QtQuick

import TimeLine



import VECreator



Item {

    id: root

    visible: viewModel.visible

    readonly property MainTimeLineLinkageViewModel viewModel: MainTimeLineLinkageViewModel {}

    

    Repeater {

        model: viewModel.linkageGroupListModel

        Repeater {

            model: LinkageSegmentListModel

            Rectangle {

                x: SegmentX

                y: SegmentY <= MainTrackSegmentY ? (SegmentY + SegmentHeight / 2) : (MainTrackSegmentY + MainTrackSegmentHeight)

                width: 2

                height: SegmentY <= MainTrackSegmentY ? (MainTrackSegmentY - y) : (SegmentY + SegmentHeight / 2 - y)

                color: BackgroundColor

                visible: MainTrackSegmentVisible && SegmentVisible &&

                    x + width > 0 && x >= MainTrackSegmentX && x < MainTrackSegmentX + MainTrackSegmentWidth &&

                    !(y >= MainTrackSegmentY && y < MainTrackSegmentY + MainTrackSegmentHeight)

            }

        }

    }

}


