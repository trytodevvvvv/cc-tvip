import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import TimeLine



import VECreator



TemplateTimelineSegment {

    id: root



    viewModel: TemplateTimelineSegmentAudioViewModel{}



    contentView: Item {

        anchors.fill: parent

        Loader {

            active: viewModel.segmentStatus === TimelineSegmentViewModel.DataReady && !viewModel.useAlbumCover

            visible: active

            anchors.fill: parent

            sourceComponent: SoundWaveRenderer {

                id: soundWaveItem

                height: parent.height

                Component.onCompleted: {

                    viewModel.setWaveItem(soundWaveItem);

                }

            }

        }

        

        Loader {

            active: viewModel.useAlbumCover

            visible: active

            width: parent.width

            height: parent.height

            anchors.centerIn: parent

            sourceComponent: Image {

                source: viewModel.albumCoverPath

                sourceSize: Qt.size(width * 2, height * 2)

            }

        }

    }



    Component.onCompleted: {

        viewModel.componentCompleted();

    }

}


