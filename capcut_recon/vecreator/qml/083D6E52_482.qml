import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import GeneralBiz



// After this ShortCut takes effect, the timeline will not affect the corresponding shortcut keys

// How to distribute the same command in different scenarios. It should be distributed after CommandMgr::registerCmdHandler is sent

Shortcut {

    id: root

    onEnabledChanged:  {

        CommandMgr.preemptedShortcut(root.sequences, root.enabled);

    }

}
