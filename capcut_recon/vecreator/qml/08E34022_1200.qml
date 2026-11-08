import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FunctionPanel



import VECreator

import Purchase

import FusionUI

PanelSettingCommonViewContentItem {

    id: root



    property var viewModel: DraftInspectorAudioEffectViewModel{}



    Loader {

        id: oldPanel

        active: {

            if (root.viewModel.handler()) {

                return !root.viewModel.handler().useNewAudioEffectsPanel()

            }

            return false

        }

        visible: active



        anchors.fill: parent

        sourceComponent: SoundAudioEffectsSettingSubView {

            anchors.fill: parent

            baseViewModel: viewModel.handler()

        }

    }



    Loader {

        id: newPanel

        active: {

            if (root.viewModel.handler()) {

                return root.viewModel.handler().useNewAudioEffectsPanel()

            }

            return false

        }

        visible: active

        

        anchors.fill: parent

        sourceComponent: VCSettingSoundAndS2SSubView {

            anchors.fill: parent

            baseViewModel: viewModel.handler()

        }

    }

}


