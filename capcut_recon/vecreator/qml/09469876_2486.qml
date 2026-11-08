import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI



Item {

    id: root



    property string mainText: ""

    property real progress: 0

    property bool showCancenBtn: true

    property bool showProgress: true

    property bool useFakeProgress: true



    signal canceled



    onVisibleChanged: {

        if (useFakeProgress) {

            if (visible) {

                progress = 0;

                fakeProgressTimer.start();

            } else {

                progress = 0;

                fakeProgressTimer.stop();

            }

        }

    }



    Timer {

        id: fakeProgressTimer

        interval: 500

        repeat: true



        onTriggered: {

            let step = (100 - progress) / 100;

            progress += step;

        }

    }





    Rectangle {

        id: themeRect

        color: LVColor.White00

        anchors{

            left: parent.left

            leftMargin:  16

            top: parent.top

             topMargin: 16

        }



        height: 48

        width: 48

        radius: width / 2

        AnimatedImage {

            id: anim

             anchors.horizontalCenter: parent.horizontalCenter

            asynchronous: true

            cache: true

            height: 48

            playing: visible

            smooth: true

            source: "qrc:/MaterialPanel/resource/Text/loading_animation.webp"

            width: 48

        }

    }



    Text {

        id: generateText

        color: LVColor.White0

        font: LVFont.H5Headline16

        text: root.mainText

        width: contentWidth

        anchors{

            left: themeRect.right

            leftMargin: 16

            top: parent.top

            topMargin:  30

        }

    }



    Text {

        id: progressText

        height: 22

        width: 22

        color: LVColor.White00

        text: Math.round(root.progress) + "%"

        font: LVFont.H5Headline16

        anchors{

            left: generateText.right

            leftMargin: 8

            top: parent.top

            topMargin:  30

        }

    }



    LVButton {

        anchors{

            right: parent.right

            rightMargin: 16

            top:parent.top

            topMargin: 30

        }



        text: i18n.tr("brand_cancel_duplicate")

        visible: root.showCancenBtn



        onClicked: {

            root.canceled();

        }

    }

}


