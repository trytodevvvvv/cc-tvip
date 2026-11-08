import QtQuick

import GeneralBiz

import FusionUI



Item {

    id: root

    

    property var txt: ""

    

    height: 20

    width: badgeText.width + 18

    

    BorderImage {

        readonly property real s: 2

        source: "qrc:/Purchase/PurchaseResources/btn_badge_bg.png"

        border.left: 8 * s

        border.top: 0

        border.right: 8 * s

        border.bottom: 0

        scale: 1 / s

        width: parent.width * s

        height: parent.height * s

        x: -width / 2 / s

        y: -height / 2 / s

    }

    Text {

        id: badgeText

        anchors.centerIn: parent

        color: "#F1CDAB"

        text: root.txt

        font: LVFont.OverlineRegular10

    }

}


