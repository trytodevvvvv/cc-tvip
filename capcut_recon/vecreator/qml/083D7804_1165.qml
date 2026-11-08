import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI

import GeneralBiz



Item {

    id: root

    anchors.fill: parent

    property var commandList: []



    Component.onCompleted: {

        let commandObjList = []

        for (let i = 0; i < root.commandList.length; i++) {

            let obj = CommandMgr.findCmdForQml(root.commandList[i])

            if (obj) {

                commandObjList.push(obj)

            }

        }

        reperter.model = commandObjList

    }

    Repeater {

        id: reperter

        //model: CommandMgr.editorShortCutList

        delegate: Item {

            Shortcut {

                sequences : modelData.shortcut

                enabled: !modelData.preempted && modelData.enabled && modelData.visible && VEShortcut.editShortcutEnabled && !VEMask.maskVisible && !OOBEWindowViewModel.OOBEEnabled

                onActivated:  {

                    CommandMgr.onShortCut(modelData.type)

                }

                onActivatedAmbiguously: {

                    onActivated()

                }

            }

        }

    }

}


