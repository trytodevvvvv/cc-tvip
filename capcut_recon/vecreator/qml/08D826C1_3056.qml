import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

import FunctionPanel

import Feedback

Window {

	id: root

    width: 172 + 8

    height: contentItem.height + arrowContainer.height

    color: LVColor.Clear

    flags: vePlatform.isOSX ? (Qt.FramelessWindowHint | Qt.Tool | Qt.WindowDoesNotAcceptFocus) : Qt.FramelessWindowHint

    property VideoAIGCSettingViewModel viewModel: null

    property int feedbackType: FeedbackAiWriterViewModel.AIGCStyle



    Rectangle {

        id: arrowContainer

        x: root.width/2 - width / 2

        anchors.top: parent.top

        width: rightArrow.width

        height: rightArrow.height

        color: LVColor.Clear

        Image{

            id: rightArrow

            anchors.fill: parent

            width: 14

            height: 7

            sourceSize: Qt.size(width, height)

            source: "qrc:/FunctionPanel/resources/AIGC/aigc_feedback_up_arrow.svg"

        }

    }



    Rectangle {

        id: contentItem

        width: 172 + 8

        height: contentText.height + 4

        anchors.top: arrowContainer.bottom

        radius: 4

        color: LVColor.Black00

        MouseArea {

            anchors.fill: parent

            hoverEnabled: true

            propagateComposedEvents: true



            onEntered: {

                console.log("[AIGCFeedbackTip]contentItem onEntered");

                root.stopCloseTimer()

            }

            onExited: {

                console.log("[AIGCFeedbackTip]contentItem onExited");

                root.startCloseTimer()

            }

        }



        Text {

            id: contentText

            anchors.top: parent.top

            anchors.left: parent.left

            anchors.leftMargin: 4

            anchors.rightMargin: 4

            anchors.topMargin: 2

            anchors.bottomMargin: 2

            width: 172

            font: LVFont.OverlineRegular10

            color: LVColor.Grey3

            textFormat: Text.RichText

            text: i18n.tr("pc_feedback_ai").arg("<a style='text-decoration:none;color:#00c1cd' href=\"aigc_feedback\">" + i18n.tr("pc_feedback_feedback") + "</a>")

            wrapMode: Text.Wrap

            onLinkActivated: {

                console.log("[AIGCFeedbackTip]onLinkActivated ", feedbackType);

                root.close()

                viewModel.trackingClickedAIGCFeedbackTip(root.feedbackType)

                viewModel.showAIGCFeedback(feedbackType)

            }

        }

    }



    Timer {

        id: closeTimer

        interval: 500

        running: false

        repeat: false

        onTriggered: {

            console.log("[AIGCFeedbackTip]closeTimer onTriggered")

            root.close()

        }

    }

    function startCloseTimer() {

        console.log("[AIGCFeedbackTip]startCloseTimer")

        closeTimer.restart()

    }

    function stopCloseTimer() {

        console.log("[AIGCFeedbackTip]stopCloseTimer")

        closeTimer.stop()

    }

}


