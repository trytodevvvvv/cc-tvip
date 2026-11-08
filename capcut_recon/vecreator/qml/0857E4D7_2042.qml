import QtQuick

import QtQuick.Controls

import FusionUI

import TimeLine



import VECreator



Item {

    id: root

    property CaptionTemplateCreatorTimelineTrackHeaderViewModel viewModel: CaptionTemplateCreatorTimelineTrackHeaderViewModel{}

    anchors.fill: parent

    Component.onCompleted: {

        viewModel.componentCompleted();

    }



    Rectangle {

        id: background

        anchors.left: parent.left

        anchors.top: parent.top

        anchors.bottom: parent.bottom

        anchors.right: foldLine.left

        visible: content.count > 1

        color: LVColor.Clear

        radius: 6

    }



    Rectangle {

        id: foldLine

        anchors.right: parent.right

        color: LVColor.Alpha4W_Line_Level1

        height: parent.height

        width: 1

    }



    ListView {

        id: content

        anchors.fill: background

        anchors.topMargin: 20

        spacing: 4

        interactive: false

        model: viewModel.headerItems

        currentIndex: viewModel.currentIndex

        delegate: Rectangle {

            width: 28

            height: 24

            color: LVColor.Clear

            radius: 4

            Image {

                id: icon

                width: 16

                height: 16

                anchors.centerIn: parent

                source: modelData.iconUrl

                sourceSize: Qt.size(width*2, height*2)

            }        

            Rectangle {

                anchors.verticalCenter: icon.verticalCenter

                anchors.left: icon.right

                anchors.leftMargin: 8

                color: LVColor.Clear

                Label {

                    text: modelData.label

                    color: LVColor.White0_Text_Primary

                    font: LVFont.OverlineRegular11

                    horizontalAlignment: Label.AlignLeft

                    verticalAlignment: Label.AlignVCenter

                    anchors.fill: parent

                }

            }

        }

    }

}


