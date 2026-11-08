7import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import VECreator

import GeneralBizUI





QUIButton {

    id: root



    property int selected_index: 0

    property var titleArray: []  // Pattern name

    property var sourceArray: []  // Mode icon

    property bool openColorMode: false

    property bool showTextOnBtn: false

    property string colorModeSvgProvider: openColorMode ? "image://modecolor/" : ""



    defaultColor: buttonMouseArea.bPressed ? LVColor.Black2 : (buttonMouseArea.containsMouse ? (openColorMode ? LVColor.Fill_TransParency_Hover :LVColor.White1A) : (openColorMode ? LVColor.Fill_TransParency_Block : LVColor.Black4))

    hoveredMaskColor: openColorMode ? LVColor.Fill_TransParency_Hover : LVColor.Clear

    checkedMaskColor: LVColor.Black4

    radius: 4

    

    signal sigModeTypeChanged(int type)

    

    onSelected_indexChanged: function(){

        modeMenu.selectIndex = root.selected_index

    }



    Item{

        anchors.fill: parent

        anchors{leftMargin: 2;rightMargin: 2;topMargin: 2;bottomMargin: 2}



        Image {

            id: mode_img

            width: visible ? 20 : 0

            height: 20

            anchors.verticalCenter: parent.verticalCenter

            sourceSize: Qt.size(width, height)

            asynchronous: false

            visible: sourceArray.length > 0

            source: {

                if (sourceArray.length <= selected_index) {

                    return ""

                }

                return colorModeSvgProvider +sourceArray[selected_index]

            }

        }

        Text {

            id: mode_text

            anchors.verticalCenter: parent.verticalCenter

            anchors.left: mode_img.right

            anchors.right: mode_drop_img.left

            anchors.leftMargin: 4

            height: 16

            color: root.textDefaultColor

            visible: root.showTextOnBtn

            text: {

                if (titleArray.length <= selected_index) {

                    return ""

                }

                return titleArray[selected_index]

            }

            font: LVFont.ButtonRegular11

        }

        Image {

            id: mode_drop_img

            width: 8

            height: 16

            anchors.verticalCenter: parent.verticalCenter

            anchors.right: parent.right

            anchors.leftMargin: 2

            sourceSize: Qt.size(width, height)

            source: colorModeSvgProvider + (modeMenu.visible ? "qrc:/HomeScene/resources/optArrowUp.svg" : "qrc:/HomeScene/resources/optArrowDown.svg")

        }

    }



    Item {

        anchors {

            top: parent.bottom

            topMargin: 5

            left: parent.left

        }



        width: 90

        height: 72



        VEModeMenu {

            id:modeMenu

            closePolicy: LVSystemInfo.isAndroid ? (Popup.CloseOnEscape | Popup.CloseOnPressOutside) : (buttonMouseArea.containsMouse ? Popup.NoAutoClose : (Popup.CloseOnEscape | Popup.CloseOnPressOutside))

            selectIndex: selected_index

            strArray: titleArray

            onSigModeTypeChanged: (mId) => {

                selected_index = mId;

                root.sigModeTypeChanged(mId);

            }

            

            

        }

    }



    MouseArea {

        property bool bPressed: false

        id: buttonMouseArea

        anchors.fill: parent

        hoverEnabled: true

        onPressed: {

            bPressed = true

        }



        onReleased: {

            bPressed = false

        }



        onClicked: {

            if(!modeMenu.visible)

                modeMenu.popup(-20, -5) // Let it show centered and close to the button some

            else

                modeMenu.close()

        }

    }

}


