import QtQuick

import QtQuick.Controls

import Qt.labs.platform

import FusionUI

import HomeScene

import Update



import VECreator

import Activity

Rectangle {

    id: rewardsTips



    property HomepageRewardTips viewModel: null



    visible: true

    radius: 8

    height: rewardTips.height + 8

    width: 164

    color: LVColor.Count_Background

    Text {

        id: rewardTips

        text: viewModel.rewardTipsContent

        wrapMode: Text.WordWrap

        font: LVFont.SubtitleRegular11

        color: LVColor.Grey4

        width: 164

        anchors {

            top: parent.top

            topMargin: 4

            left: parent.left

            leftMargin: 8

            right: parent.right

            rightMargin: 8

        }

    }



    MouseArea {

        id: hoverDetector

        anchors.fill: parent



        onClicked: function (mouse) {

            viewModel.openInnerUrl();

        }

    }

}


