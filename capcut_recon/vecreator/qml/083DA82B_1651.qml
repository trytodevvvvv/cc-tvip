rimport QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import MaterialPanel

import VECreator

import FusionUI

import GeneralBizUI

import Qt5Compat.GraphicalEffects



Window{

    id: root

    visible: false

    property string source: ""

    property string durationStr: ""

    property int sourceWidth: 0

    property int sourceHeight: 0



    function init(){

        source = ""

        durationStr = ""

        sourceWidth = 0

        sourceHeight = 0

    }



    function updateSize() {

        let ratio = sourceWidth / sourceHeight

        let max_elide = 130

        if(ratio > 1) {

            root.width = max_elide

        }else {

            root.width = max_elide * ratio

        }

        root.height = root.width / ratio

    }

    onSourceWidthChanged: updateSize()

    onSourceHeightChanged: updateSize()

    

    color: "transparent"

    flags: Qt.Window | Qt.ToolTip | Qt.FramelessWindowHint



    ImagePainter{

        id: image

        mediaSource: root.source

        anchors.fill: parent

        mediaType: ImagePainter.ImageMedia

        radius: 5

        showListCover: false

        sourceWidth: root.sourceWidth

        sourceHeight: root.sourceHeight

        Text {

            anchors.left: parent.left

            anchors.bottom: parent.bottom

            anchors.leftMargin: 6

            anchors.bottomMargin: 2

            text: root.durationStr

            font: LVFont.OverlineRegular10

            verticalAlignment: Text.AlignVCenter

            horizontalAlignment: Text.AlignHCenter

            color: "#FFFFFF"

        }

    }

}


