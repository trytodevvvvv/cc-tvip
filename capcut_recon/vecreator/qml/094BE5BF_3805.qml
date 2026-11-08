import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene

import VECreator





Rectangle {

    id: root

    width: 304

    height: itemLayout.height + 16 + 16

    color: LVColor.Black1

    radius: 8

    opacity: 0

    layer.enabled: true



    property var listModel: null

    property Item parentItem: null



    signal sigDownloadAnimationStart(real imageX, real imageY, string imagePath)



    onVisibleChanged: {

        if(visible) {

            fadeInAnim.start()

        }

    }



    Rectangle {

        id: border

        anchors.fill: parent

        border.color: LVColor.White0A

        border.width: 1

        radius: 8

        color: LVColor.Clear

        z: 1000000

    }



    MouseArea {

        id: maskMouseArea

        hoverEnabled: true

        acceptedButtons: Qt.LeftButton | Qt.RightButton

        anchors.fill: root

    }



    Column {

        id: itemLayout

        spacing: 16

        width: 272

        anchors {

            top: root.top

            topMargin: 16

            horizontalCenter: root.horizontalCenter

        }



        Item {

            id: header

            height: CAPCUT ? headerTitle.implicitHeight : 20

            width: 272



            Text {

                id: headerTitle

                color: LVColor.Text_Primary

                font: LVFont.H6Headline14

                text: i18n.tr("do_you_want_download__following_drafts")

                width: 250

                anchors.verticalCenter: header.verticalCenter

                anchors.left: header.left

                wrapMode: Text.WordWrap

            }



            QUIButton {

                id: headerCloseBtn

                width: 18

                height: width

                defaultColor: LVColor.Black4

                radius: 9

                anchors.top: header.top

                anchors.right: header.right



                defaultIconSource: "qrc:/HomeScene/resources/close_icon.svg"

                iconWidth: 18

                iconHeight: 18



                onClicked: {

                    listModel?.handClose()

                    if (root.opacity == 1) {

                       fadeOutAnim.start()

                    }

                }

            }

        }



        ListView {

            id: listview

            spacing: 16

            width: 272

            height: contentHeight

            interactive: false



            model: listModel



            delegate: CloudEntryQuickDownloadItem {

                dataViewModel: model.modelData

                mapItem: parentItem



                onSigDownloadClicked: function(imageX, imageY, imagePath){

                    sigDownloadAnimationStart(imageX, imageY, imagePath)

                }



                onSigDownloadTaskStart: {

                    listModel.downloadRemoveIndex(index)

                }

            }

        }



    }





    NumberAnimation {

        id: fadeOutAnim

        properties: "opacity"

        target: root

        from: 1

        to: 0

        duration: 250

        onStopped: {

            root.visible = false

        }

    }







    NumberAnimation {

        id: fadeInAnim

        properties: "opacity"

        target: root

        from: 0

        to: 1

        duration: 250

    }







    Component.onCompleted: {

        fadeInAnim.start()

    }



    Connections {

        target: listModel

        function onSigShouldClose() {

            // There is no item, it needs to disappear directly, no animation is needed

            if (root.opacity == 1) {

               root.opacity = 0

               root.visible = false

            }

        }

    }

}


