import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI



Item {

    id: root

    property alias backgroudColor: blurBg.color

    property alias blurSource: blur.source

    property alias blurRadius: blur.radius



    property alias enableMouseArea: blurMouseArea.visible



    signal sigMaskClicked

    signal sigMaskDoubleClicked



    Rectangle {

        id: blurBg

        anchors.fill: parent

        color: LVColor.Clear

    }



    FastBlur {

        id: blur

        anchors.fill: blurBg

        transparentBorder: true

    }



    MouseArea {

        id: blurMouseArea

        anchors.fill: parent

        hoverEnabled: true

        onClicked: {

            root.sigMaskClicked()

        }



        onDoubleClicked: {

            root.sigMaskDoubleClicked()

        }

    }

}


