import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator



LVMenu {

    id: rightMenu

    modal: true

    property LocalSubtitleMenuViewModel viewModel : null

    Action {

        text: i18n.tr("pc_delete")

        onTriggered: {

            if (viewModel) {

                viewModel.remove()

            }

        }

    }

}
