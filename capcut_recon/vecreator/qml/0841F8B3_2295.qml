import QtQuick

import QtQuick.Controls

import VECreator



GridView {

    id: root

    property alias horizontalScrollbar: horizontalScrollbar

    property alias verticalScrollbar: verticalScrollbar

    property bool isMoving: false

    boundsBehavior: Flickable.StopAtBounds

    boundsMovement: Flickable.StopAtBounds



    onContentYChanged: {

        verticalScrollbar.active = true

        isMoving = true

        verticalScrollbarHideTimer.restart()

        movingTimer.restart()

    }



    MouseArea {

        anchors.fill: parent

        visible: enabled

        enabled: root.interactive && vePlatform.isOSX12()

        onWheel: function(wheel) {

            let delta = wheel.pixelDelta.y * 0.75

            if (delta === 0) {

                delta = wheel.angleDelta.y * 0.75

            }



            if (root.atYBeginning) {

                if (delta > 0) {

                    return

                }

            } else if (root.atYEnd) {

                if (delta < 0) {

                    return

                }

            }



            let newContentY = Math.max(root.contentY - delta, 0)

            let maxContentY = root.contentHeight - root.height

            if (newContentY > maxContentY) {

                newContentY = maxContentY

            }

            root.contentY = newContentY

            

        }

        propagateComposedEvents: true

        preventStealing: true

        onClicked: mouse.accepted = false

        onPressed: mouse.accepted = false

        onPressAndHold: mouse.accepted = false

        onReleased: mouse.accepted = false

        onDoubleClicked: mouse.accepted = false

    }



    ScrollBar.vertical: ScrollBar {

        id: verticalScrollbar

        visible: true

    }



    ScrollBar.horizontal: ScrollBar {

        id: horizontalScrollbar

        visible: false

    }



    Timer {

        id: verticalScrollbarHideTimer

        interval: 200

        repeat: false

        onTriggered: {

            verticalScrollbar.active = false

            verticalScrollbarHideTimer.stop()

        }

    }

    Timer {

        id: movingTimer

        interval: 50

        onTriggered: {

            isMoving = false

            movingTimer.stop()

        }

    }

}


