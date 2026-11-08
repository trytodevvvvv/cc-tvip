	4import QtQuick

import GeneralBiz



import VECreator

import GeneralBizUI

import FusionUI

VEBaseButton {

    id: root

    property bool __focusable: true

    Accessible.name: VEQmlHelper.GetAutomationIDName(this)

    Text {

        Accessible.description: parent.Accessible.name

    }



    property bool isActivedByUser: false

    property color iconColor:  LVColor.White0

    property color bgColorOn: LVColor.Brand_Primary_Default

    property color bgColorOff: LVColor.Fill_Button_Level3

    property color disableIconColor: LVColor.Text_Primary

    property color disableBgColorOn: LVColor.Brand_Primary_Disabled

    property color disableBgColorOff: LVColor.Black2

    property real iconWidth: Math.min(root.width, root.height) / 2.0



    onDownChanged: {

        isActivedByUser = true

    }

    onCheckedChanged: {

        if (isActivedByUser) {

            animationTransition.enabled = true

        }

        else {

            animationTransition.enabled = false

        }



        state = checked ? "switchOn" : "switchOff"

        isActivedByUser = false

    }

    Component.onCompleted: {

        state = checked ? "switchOn" : "switchOff"

    }



    implicitWidth: 36

    implicitHeight: 16

    radius: width / 2.0

    checkable: true



    states: [

        State {

            name: "switchOn"

            PropertyChanges { target: root; color: root.enabled ? root.bgColorOn : root.disableBgColorOn }

            PropertyChanges { target: iconRect; x: root.width - iconRect.width - (root.height - iconRect.height) / 2.0 }

        },

        State {

            name: "switchOff"

            PropertyChanges { target: root; color: root.enabled ? root.bgColorOff : root.disableBgColorOff }

            PropertyChanges { target: iconRect; x: (root.height - iconRect.height) / 2.0 }

        }

    ]



    transitions: Transition {

        id: animationTransition

        from: "*"

        to: "*"

        ColorAnimation { target: root; property: "color" }

        PropertyAnimation { target: iconRect; property: "x" }

    }



    Rectangle {

        id: iconRect

        width: root.iconWidth

        height: width

        radius: width / 2.0

        color: root.enabled ? root.iconColor : root.disableIconColor

        anchors.verticalCenter: parent.verticalCenter

    }

}


