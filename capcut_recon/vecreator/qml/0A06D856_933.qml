import QtQuick

import FusionUI



import VECreator

QUIShapeRectangle {

    id: root



    property bool selected: true

    property bool isFirstItem: false

    property bool isLastItem: false

    property int outerRadius: 8

    property int innerRadius: 4



    signal clicked()



    color: selected ? LVColor.Fill_Button_Level2 : LVColor.Clear

    leftTopRadius: isFirstItem ? outerRadius : innerRadius

    leftBottomRadius: leftTopRadius

    rightTopRadius: isLastItem ? outerRadius : innerRadius

    rightBottomRadius: rightTopRadius



    Text {

        id: spaceText



        text: capacity

        height: lineHeight

        lineHeight: 19.6

        font: LVFont.H6Headline14

        anchors.centerIn: parent

        color: root.selected ?  LVColor.White0 : LVColor.Grey1

    }



    MouseArea {

        anchors.fill: parent

        onClicked: {

            root.clicked();

        }

    }



}


