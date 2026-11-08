import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import GlobalSettingDialog

import HomeScene



import VECreator

import Purchase

import GeneralBizUI

import account_service



RowLayout {

    id: root

    property real firstColumnWidth: 80

    property alias switchTitle: title.text

    property alias switchTip: tip.text

    property alias switchTurnOn: switchBtn.checked

    signal clicked()

    Layout.fillWidth: true



    GlobalSettingTableRowItem {

        id: title



        Layout.alignment: Qt.AlignTop

        Layout.preferredWidth : root.firstColumnWidth



        contentItem: Column {

            id: switchItem

            height: implicitHeight

            spacing: 8

            VESwitchButton {

                id: switchBtn

                width: 36

                height: 16

                enabled: true

                onClicked: {

                    root.clicked();

                }

            }

            Text {

                id: tip

                color: LVColor.Text_Secondary

                font: LVFont.OverlineRegular10

                width: parent.width

                wrapMode: Text.Wrap

            }

        }

    }

}


