import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import GeneralBiz

import FusionUI

import HomeScene

import Update



import VECreator

import Activity

import GeneralBizUI

LVModalDialog {

    id: root

    property var marginPadding: 24



    deleteOnClose: true

    fixedHeight: 403

    fixedWidth: 464

    property string imgSource: ""

    property string titleContent: ""

    property string subtitleContent: ""

    property string confirmBtnContent: ""

    Image {

        id: logoImage

        anchors.left: parent.left

        anchors.top: parent.top

        width: 464

        height: 261

        source: imgSource

        sourceSize: Qt.size(width*2, height*2)

    }



    Text {

        id: titleText

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.top: logoImage.bottom

        anchors.topMargin: marginPadding

        anchors.leftMargin: marginPadding

        anchors.rightMargin: marginPadding

        color:  LVColor.White0

        font: LVFont.H5Headline16

        verticalAlignment: Text.AlignVCenter

        text: titleContent

        wrapMode: Text.WordWrap

    }



    Text {

        id: subtitleText

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.top: titleText.bottom

        anchors.topMargin: 8

        anchors.leftMargin: marginPadding

        anchors.rightMargin: marginPadding

        color: LVColor.Grey2

        font: LVFont.ButtonRegular11

        verticalAlignment: Text.AlignVCenter

        text: subtitleContent

        wrapMode: Text.WordWrap

    }







    LVButton {

        id: agreeBtn

        enabled: true

        primary: true

        text: confirmBtnContent

        anchors {

            right:parent.right

            rightMargin: 24

            bottom: parent.bottom

            bottomMargin: 24

        }



        onClicked: {

            root.close()

        }

    }

}


