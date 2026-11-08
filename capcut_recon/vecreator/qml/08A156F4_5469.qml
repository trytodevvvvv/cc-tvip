\import QtQuick

import QtQuick.Controls

import FusionUI

import Qt5Compat.GraphicalEffects

import GeneralBizUI



MenuItem {

    id: menuItem



    property color defaultColor: LVColor.Clear

    property color hoveredColor: LVColor.Alpha8W_White_008

    property real menuSpacing: 4

    property real menuItemHeight: 28

    property bool subMenuShowing: menuItem.subMenu && menuItem.subMenu.visible

    property font textFont: LVFont.ButtonSemibold11

    property color textColor: LVColor.Text_Primary

    property color disabledTextColor: GlobalSetting.newMenuBackgroundStyle() ? LVColor.Text_Disabled : LVColor.Text_Disabled

    property string source: ""

    property int sourceWidth: 0

    property int sourceHeight: 0

    property real contentWidth: 132

    property bool isAudio: false

    property bool isSound: false



    property bool selected: false



    property var menuItemData: null

    property var menuItemHandler: null



    // We want to provide a convenient way to determine whether an Item should be displayed in Menu

    // Qt official gave a plan: https://doc.qt.io/qt-6/qml-qt-labs-platform-menu.html#dynamically-generating-menu-items

    // But it's not very useful

    // For MenuItem categories, you can set visible: false. Other types (Action, submenu) can set text to _hide_

    implicitHeight: visible ? menuItem.menuItemHeight : 0



    onTextChanged: {

        visible = text !== "_hide_"

    }



    signal sigHovered



    HoverHandler{

        id:hoverHandler

        //acceptedDevices:Qt.PointingHandCursor

        onHoveredChanged: {

            if (menuItemHandler && menuItemHandler.hoverMenuItem) {

                if (hovered) {

                    menuItemHandler.hoverMenuItem(menuItemData, true)

                    menuItem.sigHovered()



                } else {

                    menuItemHandler.hoverMenuItem(menuItemData, false)

                    console.log("Open menu item hovered false")

                }

            }

        }

    }



    padding: 8



    background: Rectangle {

        color: selected ? hoveredColor : defaultColor

        radius: 4

        anchors {

            bottomMargin: menuItem.menuSpacing / 2

            fill: parent

            topMargin: menuItem.menuSpacing / 2

        }

    }

    contentItem: Item {

        implicitWidth: 124

        implicitHeight: menuItem.menuItemHeight



        ImagePainter {

            id: cover

            anchors.verticalCenter: parent.verticalCenter

            width: 20; height: 20

            mediaSource: menuItem.source

            anchors.left: parent.left

            anchors.leftMargin: 8

            mediaType: ImagePainter.ImageMedia

            useThumbCache: true

            radius: 6

            fillMode: ImagePainter.PreserveAspectCrop

            showListCover: false

            sourceWidth: menuItem.sourceWidth

            sourceHeight: menuItem.sourceHeight

            visible: !(menuItem.isAudio && menuItem.source === "")

        }



        Rectangle {

            anchors.verticalCenter: parent.verticalCenter

            anchors.left: parent.left

            anchors.leftMargin: 8

            width: 20

            height: 20

            radius: 6

            color: menuItem.isSound ? "#020202" : "#164744"

            visible: menuItem.isAudio && menuItem.source === ""



            Image {

                anchors.centerIn: parent

                width: 11

                height: 11

                visible: !menuItem.isSound

                sourceSize: Qt.size(width * 3, height * 3)

                source: "qrc:/MaterialPanel/resource/ai_generate/audio_library/audio_bg_white.svg"

            }



            Image {

                anchors.centerIn: parent

                width: 11

                height: 11

                visible: menuItem.isSound

                sourceSize: Qt.size(43 * 3, 43 * 3)

                source: "qrc:/MaterialPanel/resource/ai_generate/audio_library/sound.svg"

            }

        }



        Text {

            id: itemText

            anchors.verticalCenter: parent.verticalCenter

            anchors.left: cover.right

            anchors.leftMargin: 6

            anchors.right: parent.right

            color: menuItem.enabled ? menuItem.textColor : menuItem.disabledTextColor

            font: menuItem.textFont

            horizontalAlignment: Text.AlignLeft

            text: menuItem.text

            textFormat: Text.PlainText

            verticalAlignment: Text.AlignVCenter

            elide: Text.ElideRight



            LVToolTip {

                id: titleTip

                anchors.fill: parent

                visible: parent.truncated

                text: parent.text

            }

        }

    }

    // Remove the indicator (check box) that comes with qt, and use self-drawing.

    indicator: Item {}



    onSubMenuShowingChanged: {

        let subMenu = menuItem.subMenu

        subMenu.parentMenu = menu

        menu.subMenuWidth = menuItem.subMenuShowing ? subMenu.width : 0

        menu.subMenuHeight

                = menuItem.subMenuShowing ? menuItem.y + subMenu.contentHeight + Math.abs(

                                                subMenu.shadowVerticalOffset)

                                            + subMenu.shadowRadius : 0

        console.log("menu.subMenuWidth: " + menu.subMenuWidth)

    }

}


