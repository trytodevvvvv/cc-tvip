import QtQuick

import QtQuick.Window

import FusionUI

import Agent



Window {

    id: root

    objectName: "quickEditPanelWindow"



    readonly property var quickEditVm: QuickEditBridge.viewModel

    readonly property rect anchorRect: quickEditVm ? quickEditVm.panelAnchorRect : Qt.rect(0, 0, 0, 0)



    property Window backgroundWindow: null



    width: panel.width

    height: panel.height

    color: "transparent"

    flags: Qt.Window | Qt.Tool | Qt.FramelessWindowHint

    transientParent: backgroundWindow



    visible: quickEditVm && quickEditVm.panelVisible



    onVisibleChanged: if (visible) updatePosition()

    onAnchorRectChanged: if (visible) updatePosition()



    function updatePosition() {

        // 
