 2023 Bytedance All rights reserved.

**************************************************************************/

import QtQuick

import HomeScene

import GeneralBiz



Window {

    id: root

    width: 28

    height: width

    color: "transparent"

    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowTransparentForInput

    x: centerX - width / 2

    y: centerY - height / 2

    property int centerX: 0//mouseIconViewModel.mouseX

    property int centerY: 0//mouseIconViewModel.mouseY

    property bool pressed: false//mouseIconViewModel.pressed

    property color mouseColor: "#00000000"



    Rectangle {

        id: mouseIcon

        anchors.fill: parent

        opacity: 0

        radius: width / 2

        color: "#00000000"

        visible: root.mouseColor != "#00000000"



        // Outer frame color

        border {

            width: 2

            color: mouseColor

        }



        // After pressing, the circle gradually becomes larger

        PropertyAnimation {

            id: iconPressAnim

            target: mouseIcon

            properties: "scale"

            from: 0.4

            to: 1.0

            duration: 150

            easing.type: Easing.OutQuart

        }

        // After being loosened, the circle gradually disappears

        PropertyAnimation {

            id: iconReleaseAnim

            target: mouseIcon

            properties: "opacity"

            from: 1

            to: 0

            duration: 250

            easing.type: Easing.OutQuart

        }

    }



    onPressedChanged: {

        if (!visible)

            return;



        // Press the mouse

        if (pressed)

        {

            iconReleaseAnim.running = false

            iconPressAnim.running = true

            mouseIcon.opacity = 1

        }

        // Release the mouse

        else

        {

            iconReleaseAnim.running = true

        }

    }

}


