import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import FusionUI

import VECreator

import PopupWndMgr

import GeneralBizUI

import GeneralBiz



Window {

    id: root



    property alias winGuideText: guideText.text

    property alias winPlayerGif: player_image.source

    property alias winPlayerGifSettingName: player_image.settingName



    color: LVColor.Clear

    flags: (vePlatform.isOSX() ? (Qt.FramelessWindowHint | Qt.Tool | Qt.WindowDoesNotAcceptFocus) : (Qt.FramelessWindowHint| Qt.Tool))

    width: contentItem.width

    height: contentItem.height



    function showGuidePanel(x, y) {

        root.x = x - root.width - 12

        root.y = y - root.height / 2 + 20

        show()

    }



    Item {

        id: contentItem

        width: 182

        height: rect.height



        Rectangle{

            id: rect

            color: LVColor.Fill_Background_Level5

            radius: 8

            width: parent.width - 6

            height: player_image.height + guideText.height + 18

            anchors {

                top: parent.top

                left: parent.left

            }



            DynamicLoadingImage {

                id: player_image

                smooth: true

                visible: true

                playing: visible

                asynchronous: true

                antialiasing: true

                width: 172

                height: 96

                anchors {

                    top: parent.top

                    topMargin: 2

                    left: parent.left

                    leftMargin: 2

                }

                fillMode: Image.PreserveAspectCrop                

                layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? visible : true



                layer.effect: OpacityMask {

                    maskSource: Rectangle {

                        radius: 8

                        visible: false

                        width: player_image.width

                        height: player_image.height

                    }

                }

            }

            Text {

                id: guideText

                anchors {

                    top: player_image.bottom

                    margins: 8

                    left: parent.left

                    leftMargin: 2

                    right: parent.right

                    rightMargin: 2

                }

                color: LVColor.White0_Text_Primary

                font: LVFont.SubtitleMedium12

                wrapMode: Text.Wrap

                verticalAlignment: Text.AlignTop

            }

        }



        Image{

            anchors.right: parent.right

            anchors.verticalCenter: parent.verticalCenter

            width: 6

            height: 12

            sourceSize: Qt.size(width * 2, height * 2)

            source: "qrc:/FunctionPanel/resources/function_assistant/polygon.svg"

        }

    }

}


