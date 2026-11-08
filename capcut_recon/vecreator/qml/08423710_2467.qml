 2023 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick 2.15



import FusionUI

// Rolling entries (revolving lantern)

Item {

    id: root

    property alias textComponet: scrollText

    property alias text: scrollText.text

    property alias color: scrollText.color

    property alias contentHeight: scrollText.contentHeight

    width: Math.min(maxWidth, scrollText.contentWidth)

    clip: true

    property real maxWidth: 100 // Maximum width of scrolling entries

    property bool isHovered: false

    property int duration: Math.max((insufficientWidth) * 50, 0) // The original value is 1500, modified to judge the scrolling speed of the entry based on the length of many (the larger the value, the slower the scrolling)



    // Total text width > maxWidth, you need to enable scrolling function

    property bool needScroll: scrollText.contentWidth > maxWidth

    property real insufficientWidth: scrollText.contentWidth - maxWidth // Inadequate width

    property bool allowAutoScroll: true

    property bool autoScroll:false



    // When floating, start rolling

    property bool startScroll: needScroll && (isHovered || autoScroll)



    // Scroll to the right

    property bool scrollToRight: true



    Timer {

        id: timer

        interval: 500

        running: false

        repeat: false

        onTriggered: {

            scrollToRight = !scrollToRight

        }

    }

    Text {

        id: scrollText

        color:  LVColor.White0

        verticalAlignment: Text.AlignVCenter

        anchors.verticalCenter: parent.verticalCenter

        x: startScroll ? (scrollToRight ? -insufficientWidth : 0) : 0

        // When scrolling to the left, turn back to the right; when scrolling to the right, turn back to the left (continuously loop)

        onXChanged: {



           if (x >= 0)

                timer.start()

           else if (x <= -insufficientWidth) {

               // autoScroll = false

               timer.start()

            }

        }



        Behavior on x {

            NumberAnimation {

                id: numberAnimation

                easing.type: Easing.Linear

                duration: root.duration

            }

        }

    }



    MouseArea {

        anchors.fill: parent

        hoverEnabled: true

        onEntered: isHovered = true

        onExited: isHovered = false

    }

}


