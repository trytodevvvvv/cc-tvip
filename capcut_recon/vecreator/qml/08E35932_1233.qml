import QtQuick

import GeneralBiz

import FusionUI

import FunctionPanel



import Purchase

import VECreator



VoiceChangeInfoView {

    id:root

    width: 62

    height: width



    LVToolTip {

        visible : root.baseViewMode? root.baseViewModel.isAiCloneAddItem : false

        anchors.fill: parent

        needFollowMouse: true

        offsetY: 5

        text: i18n.tr("pc_voice_clone_click")

    }



    MouseArea {

        visible: root.baseViewModel ? root.baseViewModel.isAiCloneToneItem : false

        anchors.fill: parent

        hoverEnabled: true

        acceptedButtons: Qt.RightButton



        onClicked: {

            if (mouse.button == Qt.RightButton) {

                menu.popup()

                root.baseViewModel.onContextMenuShow()

            }

        }

    }



    LVMenu {

        id: menu

        LVMenuItem {

            text: i18n.tr("pc_voice_clone_rename")

            onTriggered: {

                baseViewModel.renamingItem(baseViewModel)

            }

        }

        LVMenuItem {

            text: i18n.tr("pc_voice_clone_delete")

            onTriggered: {

                baseViewModel.deletingItem(baseViewModel)

            }

        }

    }

}


