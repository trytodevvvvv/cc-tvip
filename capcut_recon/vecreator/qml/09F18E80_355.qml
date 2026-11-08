-import QtQuick

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import FusionUI

import HomeScene



import VECreator

import GeneralBiz

import PopupWndMgr

Rectangle {

    id: root



    property bool subWebTab: viewModel?.subWebTab ?? false

    property real subWebTabLineX: 22

    property real subWebTabOffset: 32



    // subWebTab 
