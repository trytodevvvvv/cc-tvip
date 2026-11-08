import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import QtQuick.Window

import GeneralBiz

import FusionUI

import TimeLine



import VECreator

import GeneralBizUI

Window {

    id: root

    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput | Qt.Tool

    color: LVColor.Clear



    readonly property size dragSize: Qt.size(DragFollowInstance.width + adjustH , DragFollowInstance.height + adjustH)

    readonly property int radius: 8

    readonly property int bordW: 2

    readonly property int adjustH : 40



    onScreenChanged: {

        width = dragSize.width

        height = dragSize.height

    }



    onDragSizeChanged: {

        width = dragSize.width

        height = dragSize.height

    }



    width: dragSize.width

    height: dragSize.height

    x: DragFollowInstance.x

    y: DragFollowInstance.y



    Item{

        id: content

        objectName: "content"

        anchors.fill: parent

    }



}


