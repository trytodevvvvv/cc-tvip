import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI

import VipBiz



RowLayout {

    id: root

    height: 16

    spacing: 0



    property bool showCommerceIcon: false

    property string commerceIcon: ""

    property size commerceIconSourceSize: Qt.size(0, 0)

    property size commerceIconSize: Qt.size(0, 0)



    property bool showCommerceButton: false



    property string title: ""

    property string resultText: ""

    property bool expend: true



    signal sigExpendClicked(bool nextExpend)

    signal sigCommerceBtnClicked()



    RowLayout {

        id: expendItem

        Layout.fillHeight: true

        spacing: 0

        Text {

            id: headerTitle

            text: title

            font: LVFont.ButtonSemibold11 

            color: LVColor.White0_Text_Primary

        }



        Image {

            id: commerceIconImage

            visible: showCommerceIcon

            Layout.preferredHeight: commerceIconSize.height

            Layout.preferredWidth: commerceIconSize.width

            Layout.leftMargin: 4

            source: commerceIcon

            sourceSize: commerceIconSourceSize

        }



        Image {

            id: expendIcon

            source: expend ? "qrc:/MaterialPanel/resource/Base/expend_up.svg"

                           : "qrc:/MaterialPanel/resource/Base/expend_down.svg"

            Layout.preferredHeight: 16

            Layout.preferredWidth: 16

            Layout.leftMargin: 4

            sourceSize: Qt.size(16, 16)

        }



        MouseArea {

            anchors.fill: parent

            hoverEnabled: true

            cursorShape: Qt.PointingHandCursor

            onClicked: {

                root.sigExpendClicked(!expend)

            }

        }

        

    }



    Item {

        Layout.fillWidth: true

    }

    

    Text {

        id: smartSearchResultText

        text: resultText

        font: LVFont.OverlineRegular10

        color: LVColor.Grey2

    }



    Rectangle {

        id: joinProBtn

        visible: showCommerceButton

        radius: 4

        color: joinProBtnMouseArea.pressed ? LVColor.Alpha3W : LVColor.Alpha6W

        Layout.leftMargin: 8

        Layout.preferredHeight: ccProText.implicitHeight + 8    //top and bottom margin

        Layout.preferredWidth: ccProText.implicitWidth + 16     //left and right margin



        VipText {

            id: ccProText

            anchors.centerIn: parent

            text: CAPCUT ? i18n.tr("join_pro") : i18n.tr("pc_open_vip")

        }



        MouseArea {

            id: joinProBtnMouseArea

            anchors.fill: parent

            hoverEnabled: true

            cursorShape: Qt.PointingHandCursor

            onClicked: {

                root.sigCommerceBtnClicked()

            }

        }

    }

}


