import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FunctionPanel



import VECreator

import Purchase

import FusionUI

PanelSettingCommonViewContentColumn {

    id: root



    property var viewModel: DraftInspectorAudioBaseViewModel{}



    SoundEditSettingSubView {

        id: soundEditSettingView

        

        width: parent.width



        baseViewModel: viewModel.handler()

    }

    

    function findFlickableContainer() {

        let flickableItem = undefined;

        let p = parent;

        while (p) {

            if (p instanceof Flickable) {

                flickableItem = p;

                break;

            } else {

                p = p.parent;

            }

        }



        if (!flickableItem) {

            console.log("[track], inspector audio base, can not find the flickableItem");

            return;

        }



        soundEditSettingView.flickableContainer = flickableItem;

    }



    onParentChanged: {

        findFlickableContainer()

    }

    

    Shortcut {

        sequences: VEShortcut.voiceUp

        enabled: root.visible

        onActivated: {

            viewModel.soundEditVolumeUp(0.1, true, 20)

        }

    }

    Shortcut {

        sequences: VEShortcut.voiceDown

        enabled: root.visible

        onActivated: {

            viewModel.soundEditVolumeDown(0.1, true, -60)

        }

    }

}


