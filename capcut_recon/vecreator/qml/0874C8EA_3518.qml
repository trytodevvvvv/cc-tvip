 2023 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import MaterialPanel

import VECreator



import FusionUI

LVButton {

    property var type: WebMaterialStoreViewModel.STICKER

    height: 24 

    width:Math.max(52, contentRowImplicitWidth + 10)

    text: i18n.tr("pc_store_material")

    iconUrl: "qrc:/MaterialPanel/resource/Store/store_icon.svg"



    onClicked: {

        console.log("MaterialStore click, width:", width)

        MaterialStoreManager.showMaterialStoreWindow(type)

    }

    textColor: LVColor.Text_Primary

    contentHorizontalOffset: -2

    hoveredBackgroundColor: LVColor.Fill_Button_Level3

    normalBackgroundColor: LVColor.Fill_Button_Level2

    pressedBackgroundColor: LVColor.Black3

    visible: MaterialStoreManager.needShowMaterialStore()

}



/*



QUIButton {

    id: root

    property var defaultImageSource : "qrc:/MaterialPanel/resource/Store/store_icon.svg"

    property var descText: i18n.tr("pc_store_material")



    radius: 4

    height: visible ? 24 : 0

    width: titleText.contentWidth + icon.width + 16

    antialiasing: true

    visible: MaterialStoreManager.needShowMaterialStore()



    defaultColor: mouseArea.bPressed ? LVColor.Transparency_Black_010 : hovered ? LVColor.White1A : LVColor.Fill_Button_Level2

    hoveredMaskColor: LVColor.Clear

    checkedMaskColor: LVColor.Black4



    property var type: WebMaterialStoreViewModel.STICKER



    // Buttons and icons

    Text {

        id: titleText

        text: descText

        font: LVFont.ButtonRegular11

        color: LVColor.White0_Text_Primary

        anchors.verticalCenter: root.verticalCenter

        anchors.left: root.left

        anchors.leftMargin: 8

        width: contentWidth

    }



    Image {

        id: icon

        width: 20

        height: 20

        sourceSize: Qt.size(width * 2, height * 2)

        source: defaultImageSource

        anchors.verticalCenter: root.verticalCenter

        anchors.right: root.right

        anchors.rightMargin: 8

        visible: true

    }



    MouseArea {

        id: mouseArea

        property bool bPressed: false

        anchors.fill: parent

        onClicked: {

            console.log("MaterialStore click 222222")

            MaterialStoreManager.showMaterialStoreWindow(type)

        }

        onEntered :{

            console.log("MaterialStore enter  ", type, ",width:",root.width, ",height:",root.height, ",visible:", visible)

        }

        onExited: {

            console.log("MaterialStore exit  ", type, ",width:",root.width, ",height:",root.height, ",visible:", visible)

        }

        onPressed: {

            bPressed = true

        }

        onReleased: {

            bPressed = false

        }

    }



    Component.onCompleted: {

        console.log("MaterialStore completed  ", type, ",width:",root.width, ",height:",root.height)

    }



    onVisibleChanged:{

        console.log("MaterialStore visible  ", type, ",width:",root.width, ",height:",root.height, ",visible:", visible)

        wheelTimer.start()

    }

    Timer{

        id: wheelTimer

        repeat: false

        running: false

        interval: 200

        onTriggered: {

            console.log("MaterialStore visible delay ", type, ",width:",root.width, ",height:",root.height, ",visible:", visible)

        }

    }

}



*/
