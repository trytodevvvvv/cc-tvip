import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import TimeLine



import VECreator



TemplateTimelineSegment {

    id: root



    viewModel: TemplateTimelineSegmentVideoViewModel{}



    contentView: Item {

        anchors.fill: parent

        Loader {

            active: viewModel.segmentStatus === TimelineSegmentViewModel.DataReady

            visible: active

            anchors.fill: parent

            sourceComponent: Item {

                anchors.fill: parent

                Image {

                    id: staticCover

                    anchors.fill: parent

                    antialiasing: true

                    smooth: true

                    source: viewModel.imagePath

                    sourceSize: Qt.size(width * 2, height * 2)

                }

            }

        }

    }



    Component.onCompleted: {

        viewModel.componentCompleted();

    }

}


