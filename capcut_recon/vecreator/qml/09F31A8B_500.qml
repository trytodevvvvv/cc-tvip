import QtQuick

import QtQuick.Controls

import FusionUI

import RoughCut

import VECreator

import SceneManager



EditorLayoutComponent {

    id: root

    anchors.fill: parent



    // draft preview

    Rectangle {

        id: playerPanelParent

        objectName: "playerPanelParent"

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.top: parent.top

        anchors.bottom: parent.bottom

        radius: 16

        color: LVColor.Black00

    }

}


