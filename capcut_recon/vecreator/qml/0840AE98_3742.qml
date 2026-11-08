 2023 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick 2.0



import FusionUI

Rectangle {

    id: selectItems

    color: LVColor.Clear

    height: implicitedHeight

    opacity: enabled ? 1 : 0.2

    property var model: []

    property int selectedIndex: 0

    property int implicitedHeight: flow.implicitHeight

    property int itemHeight: 18

    property color fontColorActive:  LVColor.White0_Text_Primary

    property color fontColorNormal: LVColor.Grey5_Text_Tertiary

    property color backgroundColorActive: LVColor.Fill_Button_Level3

    property color backgroundColorNormal: LVColor.Fill_Button_Level2

    property color backgroundColorHover: LVColor.Fill_Button_Level3



    signal click()



    Flow {

        id: flow

        anchors.fill: parent

        spacing: 9

        Repeater {

            id: rept

            model: selectItems.model

            SelectItem {

                title: modelData // All, commercially available

                index: model.index

            }

        }

    }



    // Single capsule button

    component SelectItem: Item {

        id: selectItem

        width: itemBackground.width

        height: itemBackground.height

        visible: title.length != 0 || index == -1

        property string title: ""

        property int index: -1

        property bool selected: index == selectItems.selectedIndex

        Rectangle {

            id: itemBackground

            width: text.contentWidth + 16

            height: selectItems.itemHeight

            color: selected ? LVColor.Brand_Primary_Default : selectItems.backgroundColorNormal

            radius: 12

        }

        // Because the transparency of itemBackground is set when clicking, the border color is also transparent. Use a new rect to set the border

        Rectangle {

            id: borderRect

            anchors.fill: itemBackground

            radius: itemBackground.radius

            color: LVColor.Clear

            border.color: LVColor.Clear

            border.width: 0.6

        }

        Text {

            id: text

            anchors.horizontalCenter: itemBackground.horizontalCenter

            anchors.verticalCenter: itemBackground.verticalCenter

            text: selectItem.title

            font: LVFont.OverlineRegular10

            color: selectItems.fontColorNormal

        }

        MouseArea {

            id: mouseArea

            anchors.fill: parent

            cursorShape: Qt.PointingHandCursor

            hoverEnabled: selectItems.enabled

            onEntered: {

                if (!selectItem.selected) {

                    text.color = selectItems.fontColorActive

                    itemBackground.color = selectItems.backgroundColorHover

                }

            }



            onExited: {

                if (!selectItem.selected) {

                    text.color = selectItems.fontColorNormal

                    itemBackground.color = selectItems.backgroundColorNormal

                }

            }



            onPressed: {

                if (selectItems.selectedIndex !== selectItem.index)

                {

                    selectItems.selectedIndex = selectItem.index

                    selectItems.click()

                }

            }

        }

        onSelectedChanged: {

            itemBackground.color = selected ? selectItems.backgroundColorActive : selectItems.backgroundColorNormal

            borderRect.border.color = selected ? LVColor.Brand_Primary_Line : "transparent"

            text.color = selected ? selectItems.fontColorActive : selectItems.fontColorNormal

        }

    }

}


