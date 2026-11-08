fimport QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import HomeScene

import FusionUI

import VECreator

import GeneralBizUI



QUIShapeRectangle {

    id: root



    property var listModel

    property Component toolListDelegate

    //property alias ctx: toolList.contentX

    //property alias spacing: toolList.spacing  

    property color gradientStart: Qt.rgba(16/255, 16/255, 20/255, 0)

    property color gradientEnd: Qt.rgba(16/255, 16/255, 20/255, 0.9)

    property var itemWidth: 0

    signal rangeChanged()



    // 
