Timport QtQuick

import QtQuick.Window

import QtQuick.Controls

import GeneralBiz

import FusionUI

import TimeLine

import Player



import VECreator

import GeneralBizUI

import PopupWndMgr

import Qt5Compat.GraphicalEffects

VEAnimCommonButton {

    id: root

    property int iconButtonWidth: 24

    property int iconButtonHeight: 24

    property int iconButtonSpace: 16



    /*

    * The attributes that need to be passed in are: text, enabled, checked, shortcut, itemVisible, separator, subItems

    * Click: Call the clickItem interface

    */

    property var itemData

    property var itemHandler : null

    signal click(var v)



    width: iconButtonWidth

    height: iconButtonHeight

    enabled: itemData.enabled

    checked: itemData.checked

    visible: itemData.visible

    radius: 4

    doubleClickEnabled: false

    autoRepeatDelay: 0

    anchors.verticalCenter : parent.verticalCenter

    //anchors.left: parent.left

    // Automated testing requires

    Accessible.name: itemData.accessibleName

    Text {

        Accessible.description: itemData.accessibleName

    }



    title: ""

    toolTips: itemData.showTooltips ?  itemData.text + VEShortcut.textOf(itemData.shortcut) : null

    vipIdentifier: {

        if (itemHandler && itemHandler.isNewToolbar) {

            return ""

        }

        return itemData.vipIdentifier

    }

    Loader {

        active: itemData.showFeatureDots

        visible: active

        property int dotWidth: 6

        sourceComponent: Rectangle {

            width: dotWidth

            height: dotWidth

            radius: height / 2

            color: LVColor.Brand_Primary_Default

        }

        onLoaded: {

            item.x = Qt.binding(function () {

                return parent.width

            })

            item.y = 0

        }

    }



    defaultColor: LVColor.Clear

    hoveredBgColor: LVColor.Hover_Btn_Level2

    activedBgColor: LVColor.Black1

    disabledBgColor: LVColor.Clear

    checkedBgColor: LVColor.Enable_New_Color_Table ? LVColor.Black0_Btn_Level1 : LVColor.Black1

    color: {

        return itemData.checked ? checkedBgColor : defaultColor

    }



    defaultIconSource: {

        return itemData.icon

    }

    disabledIconSource: itemData.icon

    iconWidth: iconButtonWidth

    iconHeight: iconButtonHeight

    iconSourceSize: Qt.size(iconButtonWidth * 2, iconButtonHeight * 2)



    onClicked: {

         click(itemData)

         if (itemHandler) {

             let globalPt = mapToGlobal(0, root.height);

             itemHandler.clickItem(itemData, globalPt)

         }

    }

}
