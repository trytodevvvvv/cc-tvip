import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI

import GeneralBiz



Item {

    anchors.fill: parent

    property string shortCutFrom: ""

    readonly property string shortCutGroup: "MultiCamera"

    Repeater {

        model: ["1","2","3","4","5", "6","7","8","9"]

        delegate: Item {

            Connections {

                target: VEShortcut

                function onSigDiscardChanged() {

                    seq.enabled = VEShortcut.editShortcutEnabled && !VEShortcut.enableShortCut(seq.sequences)

                }

                function onOnSave() {

                    onSigDiscardChanged()

                }

            }

            Shortcut {

                id: seq

                sequences : [modelData]

                enabled: VEShortcut.editShortcutEnabled && !VEShortcut.enableShortCut(sequences)

                onActivated:  {

                    VEShortcut.sigShortKey(shortCutGroup, modelData, shortCutFrom)

                }

                onActivatedAmbiguously: {

                    onActivated()

                }

            }

        }

    }

}


