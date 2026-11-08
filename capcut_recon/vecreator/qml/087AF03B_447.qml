import QtQuick

import FusionUI

import MaterialPanel



import VECreator

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBizUI





Item {

    width:9

    height:24

    property bool hideSeperateLine: false

    Rectangle {

        id: seperateRect

        anchors.centerIn:parent

        width: 1

        height: 8

        color: hideSeperateLine? LVColor.Clear : Qt.rgba(1,1,1,0.12)// LVColor.Alpha10W_White_01

    }

}
