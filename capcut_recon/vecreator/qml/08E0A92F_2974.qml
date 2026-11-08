import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import FunctionPanel



import VECreator

import GeneralBizUI

Item {

    id: root

    height: 24

    

    signal changeEmojiBtnClicked()

    signal enableEmojiBtnClicked(var checked)

    

    Rectangle {

        id: imageBackground

        width: 24

        height: 24

        color: LVColor.Cloud_Space_Background

        radius: 4

        anchors.left: parent.left

        Layout.alignment: Qt.AlignVCenter

        clip: true



        Image {

            id: icon

            width: 16

            height: 16

            anchors.centerIn: parent

            sourceSize: Qt.size(width * 2, height * 2)

            opacity: emojiVisible ? 1.0 : 0.5

            source: emojiFilePath ? ((vePlatform.isOSX() ? "file://" : "file:///") + emojiFilePath) : ""

        }

    }

    

    Text {

        id: emojiText

        anchors.left: imageBackground.right

        anchors.leftMargin: 8

        anchors.verticalCenter: parent.verticalCenter

        color: emojiVisible ? LVColor.Grey5 : LVColor.Grey0

        font.pixelSize: 12

        text: i18n.tr("pc_emoji_number").arg(index)

        verticalAlignment: Text.AlignVCenter

        horizontalAlignment: Text.AlignHCenter

    }

    

    Image {

        source: emojiVisible ? "qrc:/FunctionPanel/resources/Text/AiEmoji/emoji_replace.svg" 

                : "qrc:/FunctionPanel/resources/Text/AiEmoji/emoji_replace_disabled.svg"

        width: 16

        height: 16

        smooth: true

        antialiasing: true

        sourceSize: Qt.size(width * 2, height * 2)

        anchors.right: enableEmojiBtn.left

        anchors.rightMargin: 12

        anchors.verticalCenter: parent.verticalCenter

        

        MouseArea {

            anchors.fill: parent

            onClicked: {

                if (!emojiVisible) {

                    return

                }

                root.changeEmojiBtnClicked()

            }



            LVToolTip {

                anchors.fill: parent

                visible: parent.enabled

                text: emojiVisible ? i18n.tr("pc_emoji_replace_title") : i18n.tr("pc_emoji_cannot_replace_hidden")

            }

        }

    }

        

    VESwitchButton {

        id: enableEmojiBtn

        property bool emojiVisibleDummy: emojiVisible

        anchors {

            verticalCenter: parent.verticalCenter

            right: parent.right

            rightMargin: 12

        }

        checked: emojiVisible

        onClicked: {

            root.enableEmojiBtnClicked(checked)

        }

        // After onClicked, checked and emojiVisible will be unbined. Here we listen to the changes in emojiVisible and actively set the checked state.

        onEmojiVisibleDummyChanged: {

            enableEmojiBtn.checked = emojiVisible

        }

    }

}


