import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

import PersonalPage

Item{

    id: root

    property string curPanelName: ""

    readonly property string emptyImageUrl: PersonalPageConverter.trEmptyImageUrl(curPanelName)

    readonly property string emptyText: PersonalPageConverter.trEmptyText(curPanelName)

    ColumnLayout {

        anchors.horizontalCenter: parent.horizontalCenter

        anchors.verticalCenter: parent.verticalCenter

        Image {

            id: image

            source: emptyImageUrl

            Layout.alignment: Qt.AlignHCenter

            Layout.preferredHeight: 80

            Layout.preferredWidth: 140

        }

        Text {

            id: textEmpty

            color: LVColor.Grey1

            font: LVFont.SubtitleRegular12

            text: emptyText

            Layout.topMargin: 16

            Layout.alignment: Qt.AlignHCenter

        }

    }

}


