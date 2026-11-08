Fimport QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene

import MaterialPanel

import VipBiz



import VECreator

import account_service

import GeneralBizUI



Item {

    id: root



    property string buttonText: i18n.tr("pc_upload_material")

    property string subtitleText: i18n.tr("pc_support_all_media_formats")

    signal clicked(Item importBtn)



    anchors {

        top: parent.top

        topMargin: 12

        left: parent.left

        leftMargin: 12

        right: parent.right

        rightMargin: 12

    }



    height: 134



    QUIShapeRectangle {

        anchors.fill: parent

        radius: 8

        color: mouseArea.pressed ? LVColor.Transparency_Black_010 : (mouseArea.containsMouse ? LVColor.Fill_Button_Level3 : LVColor.Fill_Button_Level2)

        borderWidth: 1

        borderColor: LVColor.White1A

        borderStyle: Qt.DashLine

        dashPattern: [1, 2]

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true



        onClicked: {

            root.clicked(root)

        }

    }



    Item {

        id: btnContent

        anchors.centerIn: parent



        height: importRow.height + 8 + subtitle.height

        width: Math.max(importRow.width, subtitle.width)



        Row {

            id: importRow

            spacing: 9



            anchors {

                horizontalCenter: parent.horizontalCenter

                top: parent.top

            }



            Rectangle {

                width: 18

                height: width

                radius: 9

                color: LVColor.Brand_Primary_Default

                anchors.verticalCenter: parent.verticalCenter



                Image {

                    source: "qrc:/MaterialPanel/resource/Media/addMedia.svg"

                    anchors.fill: parent

                    sourceSize: Qt.size(width * 2, height * 2)

                }

            }



            Text {

                font: LVFont.Body13

                text: root.buttonText

                color: LVColor.Text_Primary

                anchors.verticalCenter: parent.verticalCenter

            }

        }



        Text {

            id: subtitle

            anchors {

                horizontalCenter: parent.horizontalCenter

                top: importRow.bottom

                topMargin: 8

            }

            width: Math.min(subtitle.implicitWidth, root.width - 24 - 24)

            text: root.subtitleText

            wrapMode: Text.WordWrap

            color: LVColor.Text_Tertiary

            lineHeight: 16

            lineHeightMode: Text.FixedHeight

            font: LVFont.ButtonRegular11

            horizontalAlignment: Text.AlignHCenter

            verticalAlignment: Text.AlignVCenter

        }

    }

}


