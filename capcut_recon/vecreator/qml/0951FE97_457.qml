Vimport QtQuick

import QtQuick.Window

import GeneralBizUI as MemoryConfig

import FusionUI

import HomeScene



Rectangle {

    id: root



    anchors.fill: parent



    radius: 4

    color: LVColor.Clear



    signal renameProject(var inRename)



    // viewModel

    property HomePageLocalDraftViewModel rootViewModel: null

    property var baseViewModel: null



    property string strEntryId: ""

    property string strSpaceId: ""



    // 
