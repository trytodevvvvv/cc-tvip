import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import QtQuick.Window

import GeneralBiz

import FusionUI

import TimeLine



import VECreator

import GeneralBizUI

Item {

    id: root



    readonly property int itemCount: DragFollowInstance.itemCount

    readonly property string imageSource: DragFollowInstance.imageSource

    readonly property double itemOpacity: DragFollowInstance.itemOpacity

    readonly property int radius: 12

    readonly property int adjustH : 40



    anchors.fill: parent



    Item {

        id: images

        anchors.fill: parent

        opacity: itemOpacity

        anchors.margins: adjustH/2



        EMRoundedImage {

            width: DragFollowInstance.width

            height: DragFollowInstance.height

            anchors.centerIn: parent

            radius: root.radius

            color: LVColor.Alpha30B_Black_035

            contentImage: Image {

                id: dragImg

                fillMode: Image.PreserveAspectCrop

                clip: true

                source: imageSource

                sourceSize: AppPerformanceGlobalConfig.qmlImageSourceSizeEnable

                            ? AppPerformanceGlobalConfig.imageSourceSizeForItem(this,

                                  imageSource,

                                  DragFollowInstance.width,

                                  DragFollowInstance.height)

                            : undefined

            }

        }

    }

    QUIButton {

        id: transmissionCount

        visible: itemCount > 1

        anchors {

            horizontalCenter: images.right

            verticalCenter: images.top

        }

        width: itemCount < 10 ? 14 : (itemCount < 100 ? 27 : 40)

        height: 14

        radius: 7

        antialiasing: true

        defaultColor: LVColor.Brand_Primary_Default

        title: itemCount < 100 ? itemCount : "99+"

        titleFont: LVFont.OverlineRegular10

        imageAsynchronous:true

    }

}


