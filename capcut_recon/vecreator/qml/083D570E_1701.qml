import QtQuick

import QtQuick.Controls

import FusionUI

import VECreator





Item {

    id: root



    property string buttonId: ""

    property color  defaultColor: LVColor.Black0

    property color  hoverColor:  LVColor.White0A

    property alias  text: selectItemText.text

    property alias  textColor: selectItemText.color

    property bool isHovered: false



    signal clickItem(var value)



    width: 100

    height: 28



    Rectangle {

        id: selectItemBg

        anchors {

            fill: parent

        }

        radius: 4

        color: root.defaultColor

    }



    Text{

        id:selectItemText

        anchors{

            verticalCenter: parent.verticalCenter

            left: parent.left

            right: parent.right

            leftMargin: 8

            rightMargin: 8

        }

        color: LVColor.Brand_Primary_Default

        font: LVFont.ButtonSemibold11

        text: ""

        verticalAlignment: Text.AlignVCenter

    }



    MouseArea{

        anchors.fill: parent

        hoverEnabled: true

        onClicked: {

            console.log('onClickItemCallback')

            clickItem(buttonId)

        }



        onEntered: {

            console.log('onEntered')

            selectItemBg.color = root.hoverColor

            isHovered = true

        }



        onExited: {

            console.log('onExited')

            selectItemBg.color = root.defaultColor

            isHovered = false

        }

    }



    onIsHoveredChanged: {

        if (isHovered) {

            selectItemBg.color = root.hoverColor

        } else {

            selectItemBg.color = root.defaultColor

        }

    }

}




