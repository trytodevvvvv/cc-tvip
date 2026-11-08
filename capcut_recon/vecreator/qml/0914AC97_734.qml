import QtQuick

import FusionUI



Window {

    id: root

    color: "transparent"

    flags: Qt.FramelessWindowHint | Qt.Tool

    visible: false



    Rectangle {

        anchors.fill: parent

        color: LVColor.Black00

        opacity: 0.6

        radius: {

            if (LVSystemInfo.isWin) {

                return 0

            } else {

                if (root.transientParent?.visibility === Window.FullScreen) {

                    return 0

                }

                if (LVSystemInfo.isMacMojave || LVSystemInfo.isMacCatalina) {

                    return root.transientParent?.modality === Qt.WindowModal ? 0 : 8

                }

                return 10

            }

        }

    }

}


