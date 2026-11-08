import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI



import MaterialPanel

Item {

    id: root

    property bool enabled: true

    signal click()

    height: 16

    width: doubleStar.width + inspirationText.anchors.leftMargin + inspirationText.implicitWidth + inspirationText.anchors.rightMargin + arrow.width

    opacity: enabled ? 1 : 0.2

    anchors {

        right: parent.right

        top: parent.top

    }

    Image {

        id: doubleStar

        width: 16

        height: 16

        anchors {

            left: parent.left

            verticalCenter: parent.verticalCenter

        }

        source: "qrc:/FunctionPanel/resources/AIGC/aigc_credit_inspiration.svg"

        sourceSize: Qt.size(width, height)

    }

    

    Text {

        id: inspirationText

        anchors {

            left: doubleStar.right

            right: arrow.left

            leftMargin: 4

            rightMargin: 4

            verticalCenter: parent.verticalCenter

        }

        font: LVFont.SubtitleSemibold12

        text: i18n.tr("pc_ai_effect_inspiration")

    }

    LinearGradient {

        anchors.fill: inspirationText

        source: inspirationText

        start: Qt.point(0, 0)

        end: Qt.point(inspirationText.width, 0)

        gradient: Gradient {

            GradientStop { position: 0.0286; color: "#05BDE2" }

            GradientStop { position: 0.9857; color: "#7358FF" }

        }

    }

    

    Image {

        id: arrow

        width: 12

        height: 12

        anchors {

            right: parent.right

            verticalCenter: parent.verticalCenter

        }

        source: "qrc:/FunctionPanel/resources/AIGC/purple_right_arrow.svg"

        sourceSize: Qt.size(width, height)

    }

    

    MouseArea {

        id: inspirationMouseArea

        anchors.fill: parent

        enabled: parent.enabled

        onClicked: {

            root.click()

        }

    }

}


