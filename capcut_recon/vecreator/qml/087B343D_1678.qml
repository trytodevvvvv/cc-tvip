import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import VECreator



LVCollectionExtendView {

    id: root



    readonly property bool showSubText: showTitle && subText.length > 0



    property string title: ""

    property string subText: ""

    property bool showTitle: true



    color: LVColor.Clear

    anchors {

        left: parent ? parent.left : undefined

        right: parent ? parent.right : undefined

        leftMargin: 12

        rightMargin: 20

    }

    height: showSubText ? (titleText.height + 4 + subTextText.height) : 20



    Text {

        id: titleText

        Accessible.name: "LVCollectionExtendView:" + title

        Accessible.description: "LVCollectionExtendView:" + title

        text: title

        anchors {

            left: parent ? parent.left : undefined

            top: parent ? parent.top : undefined

            verticalCenter: (parent != null && !root.showSubText) ? parent.verticalCenter : undefined

        }



        color: LVColor.Text_Primary

        font: LVFont.ButtonRegular11

        visible: showTitle

    }



    Text {

        id: subTextText

        Accessible.name: "LVCollectionExtendView:subText:" + subText

        Accessible.description: "LVCollectionExtendView:subText:" + subText

        text: subText

        anchors {

            left: parent ? parent.left : undefined

            right: parent ? parent.right : undefined

            top: titleText.bottom

            topMargin: 4

        }



        color: LVColor.Text_Tertiary

        font: LVFont.OverlineRegular10

        elide: Text.ElideRight

        visible: root.showSubText

    }

}


