(import QtQuick

import FusionUI

import VECreator



Loader {

    id: root



    property bool deferCreation: LVSystemInfo.isAndroid && AppPerformanceGlobalConfig.deferUnvisitedMaterialPanelQmlCreationEnable

    property bool loadEnabled: true

    property bool loadWhen: visible

    readonly property bool hasBeenVisited: state.visited

    // 
