import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import TimeLine



import VECreator

Rectangle {

    id: root



    property SegmentKeyframeMgr segKeyframeMgr : null

    width: parent.width

    height: visible ? childrenRect.height : 0

    color: LVColor.Black1

    onHeightChanged: {

        if(segKeyframeMgr){

            segKeyframeMgr.panelHeight = root.height;

        }

    }

    Column {

        id: contentColumn

        width: parent.width

        anchors.top: parent.top

        anchors.topMargin:spacing

        Repeater {

            id: propertyGroup

            model: segKeyframeMgr.keyframeGroupList



            Item {

                height: separateLine.height + keyframeGroup.height

                width: parent.width

                anchors.left: parent.left



                Rectangle {

                    id: separateLine

                    antialiasing: true

                    color: LVColor.Black1

                    height: 1

                    width: parent.width

                    anchors.left: parent.left

                }

                SegmentKeyframeGroup {

                    id: keyframeGroup

                    width: parent.width

                    anchors.left: parent.left

                    anchors.top: separateLine.bottom



                    keyframeGroupValue : modelData

                    segKeyframeMgr: root.segKeyframeMgr

                }

            }

        }

    }

}


