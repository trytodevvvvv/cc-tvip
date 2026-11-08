Himport QtQuick

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBizUI



QUIShapeRectangle {

    id: root

    height: 20

    property alias categoryListModel: categoryRepeater.model

    property var currentKey: ""

    

    signal tabClicked()

    

    ListModel {

        id: categoryModel

    }

    

    ColumnLayout {

        Flow {

            id: categoryFlow

            spacing: 10

            width: undefined

            height: 24



            Repeater {

                id: categoryRepeater



                delegate: QUIButton {

                    property bool indexChecked: root.currentKey === key

                    checkable: true

                    hoverEnabled: true

                    hoveredMaskColor: LVColor.Fill_Button_Level3

                    disabledMaskColor: Qt.rgba(39.0 / 255, 39.0 / 255, 42.0 / 255, 0.9)

                    activedMaskColor: Qt.rgba(0.0, 0.0, 0.0, 0.6)

                    defaultColor: indexChecked ? LVColor.Fill_Button_Level3 : LVColor.Fill_Button_Level2

                    defaultBorder.color: LVColor.Brand_Primary_Line

                    height: 24

                    radius: 21

                    titleFont: LVFont.SubtitleSemibold11

                    textDefaultColor: indexChecked ? LVColor.White0_Text_Primary : LVColor.Grey5_Text_Tertiary

                    textActivedColor: LVColor.White0_Text_Primary

                    title: name

                    textLeftMargin: 12

                    textRightMargin: 12

                    isTextWrap: false



                    onClicked: {

                        root.currentKey = key

                        root.tabClicked()

                    }

                }

            }

        }

    }

}


