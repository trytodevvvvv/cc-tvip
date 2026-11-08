import QtQuick 2.15

import QtQuick.Window 2.15



Window {

    id: root

    width: parent.width

    height: parent.height

    visible: true

    flags: Qt.Window | Qt.FramelessWindowHint | Qt.Tool



    property bool showPlayBtn: true



    signal hotspotClicked()



    Item {

        anchors.fill: parent

        visible: showPlayBtn



        Image {

            id: playBtn

            width: 48

            height: 48

            anchors.centerIn: parent

            source: "qrc:/GeneralBiz/resources/AIGroup/play.svg"

            sourceSize.width: 48

            sourceSize.height: 48

        }

    }



    MouseArea {

        anchors.fill: parent

        onClicked: {

            root.hotspotClicked()

        }

    }

}
