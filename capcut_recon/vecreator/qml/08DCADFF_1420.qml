import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

import FunctionPanel

PanelItem {

    id: root

    signal doubleClicked()

    signal contentWidthClicked()

    property color textColor: LVColor.Text_Primary

    property color disabledColor: LVColor.Text_Disabled

    property font textFont: LVFont.ButtonRegular11

    property string text: ""

    property bool useImplicitWidth: false

    width: itemComponentLoader.item?.width ?? 0



    itemComponent: VETextWithTip {

        id: titleText

        color: root.enabled ? root.textColor : root.disabledColor

        font: root.textFont

        text: root.text

        horizontalAlignment: Text.AlignLeft

        verticalAlignment: Text.AlignVCenter

        width: (root.useImplicitWidth || root.inTopLeft) ? implicitWidth : Math.min(CAPCUT ? 60 : 48, implicitWidth)

        elide: Text.ElideRight

        MouseArea {

            id: clickArea

            anchors.fill: parent

            onDoubleClicked: (mouse) => {

                root.doubleClicked()

            }

            LVToolTip {

                anchors.fill: parent

                visible: titleText.truncated

                text: titleText.text

            }

        }

        Component.onCompleted: {

            root.height = titleText.contentHeight

            root.width = titleText.contentWidth

        }

    }

}


