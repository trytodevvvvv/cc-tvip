2import QtQuick

import QtQuick.Layouts

import FusionUI



Item {

    id: root



    property string title

    property string value

    property alias popupAnchor: valueButton

    signal clicked



    implicitHeight: 22



    RowLayout {

        anchors.fill: parent

        spacing: 8



        Text {

            Layout.preferredWidth: 112

            text: root.title

            color: LVColor.Text_Primary

            font: LVFont.BodyRegular11

            elide: Text.ElideRight

        }



        Rectangle {

            id: valueButton



            Layout.fillWidth: true

            Layout.preferredHeight: 22

            radius: 4

            color: selectorMouse.containsMouse ? LVColor.Fill_Button_Level3 : LVColor.Fill_Button_Level2



            RowLayout {

                anchors.fill: parent

                anchors.leftMargin: 8

                anchors.rightMargin: 4

                spacing: 4



                Text {

                    Layout.fillWidth: true

                    text: root.value

                    color: LVColor.Text_Primary

                    font: LVFont.BodyMedium11

                    elide: Text.ElideRight

                }



                Image {

                    Layout.preferredWidth: 16

                    Layout.preferredHeight: 16

                    source: "qrc:/MaterialPanel/resource/Base/ai_font/Down_arrow.png"

                    sourceSize: Qt.size(width * 2, height * 2)

                    fillMode: Image.PreserveAspectFit

                }

            }



            MouseArea {

                id: selectorMouse



                anchors.fill: parent

                hoverEnabled: true

                cursorShape: Qt.PointingHandCursor

                onClicked: root.clicked()

            }

        }

    }

}


