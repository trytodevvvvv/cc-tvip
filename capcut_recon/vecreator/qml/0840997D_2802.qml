 2024 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import MaterialPanel

import VECreator



import FusionUI

MaterialCommonFilterButton {

    id: root



    property var filteMenu: null

    popup_visible: filteMenu?.visible ?? false

    filter_no_condition: root.selectedIndex === 0

    onClicked: {

        filterMenuContainer.createMenu()

        if (!filteMenu.visible) {

            filteMenu.open()

        }

        else {

            filteMenu.close()

        }

    }



    property int selectedIndex: 0

    property var model: []

	

    Item {

        id: filterMenuContainer

        anchors {

            top: parent.bottom

            topMargin: 5

            right: parent.right

        }



        width: filteMenu.width

        height: filteMenu.height

    

        function createMenu() {

            if(!filteMenu) {

                filteMenu = filterMenuComponent.createObject(filterMenuContainer)

            }

        }



        Component.onCompleted: {

            if(!AppPerformanceGlobalConfig.hideItemUiOptimizeEnable) {

                createMenu()

            }

        }

    }



    Component {

        id: filterMenuComponent

        VEFilterMenu {

            closePolicy: root.containsMouse ? Popup.NoAutoClose : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)

        }

    }

    

    component VEFilterMenu: LVMenu {

        id: rootMenu

        title: i18n.tr("pc_cloud_filter_type")

        implicitWidth: menuItemWidth + 12



        property int menuItemWidth: 88

        property int menuItemHeight: 28



        property color menuItemSelectedColor: LVColor.Clear



        property bool filterMoiveVisible: true



        Repeater {

            model: root.model



            LVCheckableMenuItem {

                id: menuItem

                text: modelData

                textFont: LVFont.ButtonSemibold11

                menuItemHeight: 30

                checked: index === selectedIndex

                MouseArea {

                    anchors.fill: parent

                    onClicked: {

                        selectedIndex = index

                        rootMenu.close()

                    }

                }



                // Automatically change width according to text length

                onContentWidthChanged: {

                    rootMenu.menuItemWidth = Math.max(

                                rootMenu.menuItemWidth,

                                menuItem.contentWidth + menuItem.leftPadding + 10)

                }

            }

        }

		

		onCloseMenu: {

			//setIconSource(false)

		}

    }

}


