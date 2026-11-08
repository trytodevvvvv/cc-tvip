import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import QtQuick.Layouts

import GeneralBiz

import FusionUI



import VECreator

import HomeScene

import GeneralBizUI

Rectangle {

	id: root

	property int selectIndex: -1

    property CCReviewCloudFileItem itemViewModel: null

    property string name: itemViewModel ? itemViewModel.name : ""

    property string coverStr: itemViewModel ? itemViewModel.cover : ""

    property string durationStr: itemViewModel ? itemViewModel.duration : ""

    property bool selected: itemViewModel ? itemViewModel.selected : false



	color: mouseArea.containsMouse ? LVColor.White0A : LVColor.Clear

    radius: 4

	width: 420

	height: 40



	VERadioButton {

	    id: checkBox

	    anchors{

            left: parent.left

            leftMargin: 8

            verticalCenter: parent.verticalCenter

        }

        width: 12

        height: 12

        indicatorRec.border.width: 1

        checked: selected

	}



	EMRoundedImage {

        id: image

        width: 36

        height: 36

        color: LVColor.Black00

        radius: 4

        anchors {

            left: checkBox.right

            leftMargin: 16

            verticalCenter: parent.verticalCenter

        }



        contentImage: Image {

             source: coverStr

             asynchronous: true

             smooth: false

             antialiasing: true

             fillMode: Image.PreserveAspectFit

        }

    }



    Text {

        id: itemName

        text: name

        anchors {

            left: image.right

            leftMargin: 16

            right: duration.left

            rightMargin: 16

            verticalCenter: parent.verticalCenter

        }

        horizontalAlignment: Text.AlignLeft

        color: LVColor.Grey3

        font: LVFont.ButtonRegular11

        elide: Text.ElideRight

        textFormat: Text.PlainText

    }



    Text {

        id: duration

        text: durationStr

        anchors {

            right: parent.right

            rightMargin: 8

            verticalCenter: parent.verticalCenter

        }

        width: 50

        horizontalAlignment: Text.AlignRight

        color: LVColor.Grey3

        font: LVFont.ButtonRegular11

        elide: Text.ElideRight

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true

        onClicked: { itemViewModel?.clicked(); }

    }



}
