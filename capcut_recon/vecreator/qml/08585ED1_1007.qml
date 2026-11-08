import QtQuick

import GeneralBiz

import FusionUI

import TimeLine

import Player



import VECreator

Item {

    id: root

    readonly property TemplateTimelineCanvasViewModel viewModel: TemplateTimelineCanvasViewModel {}

    property VEPlayerViewModelImp playerViewModel: viewModel.playerViewModel

    property bool isBlockOnlyShowCursor: playerViewModel.blockDialog != null

    property bool isReadyToRecord: playerViewModel.isReadyToRecord



    width: viewModel.width

    height: viewModel.height

    Component.onCompleted: {

        viewModel.componentCompleted();

    }



    Shortcut {

        id:playPauseShortcut

        sequences: VEShortcut.togglePlay

        autoRepeat: false

        enabled: root.visible && (!isBlockOnlyShowCursor || !isReadyToRecord) && !VEMask.maskVisible

        onActivated: {

            playerViewModel.playOrPauseClicked(true)

        }

        onActivatedAmbiguously: {

            playerViewModel.playOrPauseClicked(true)

        }

    }

}


