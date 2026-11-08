Himport QtQuick

import FeedFlow

import FusionUI



Item {

    id: root



    width: (parent.Window.window?.width ?? 0)

    height: (parent.Window.window?.height ?? 0) + 10

    x: parent.mapFromGlobal((parent.Window.window?.x ?? 0), 0).x

    y: parent.mapFromGlobal(0, (parent.Window.window?.y ?? 0)).y

    z: 1



    signal clicked()



    onVisibleChanged: {

        if (visible) {

            let parentWin = parent.Window.window;

            if (parentWin) {

                parentWin.x = parentWin.x + 1

                parentWin.x = parentWin.x - 1

                parentWin.y = parentWin.y + 1

                parentWin.y = parentWin.y - 1

            }

        }

    }

    Rectangle {

        anchors.fill: parent

        color: FeedFlowUtils.templateArchOptEnabled ? LVColor.Black00 : "#F229292D"   // Temporary colors not included in the color library. LVColor.Black00

        opacity: 0.8

    }



    // When the secondary pagination is displayed, the background position mouse event is intercepted

    MouseArea{

        anchors.fill: parent

        hoverEnabled: true

        onClicked:{

            root.clicked()

        }

        onPositionChanged: {}

        onEntered: {}

        onExited: {}

        onDoubleClicked: {}

        onPressed: {}

        onReleased: {}

        onWheel: {}

    }

}


