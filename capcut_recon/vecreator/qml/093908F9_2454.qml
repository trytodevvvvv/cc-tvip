import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Shapes

import QtQuick.Window

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI



QUIShapeRectangle {

    id: root

    property string iconSource: ""

    property int iconWidth: 16

    property int iconHeight: 16

    property bool svgIcon: false

    property string titleText: ""

    property string subtitleText: ""

    

    width: parent.width

    height: 36

    property var viewModel: null // ViewModel with openUploadWebsite() method

    

    radius: 6

    borderWidth: 1

    borderColor: mouseArea.containsMouse ? Qt.rgba(255, 255, 255, 0.09) : Qt.rgba(255, 255, 255, 0.08)

    borderStyle: Qt.DashLine

    dashOffset: 0

    dashPattern: [1,3]

    color: mouseArea.containsMouse ? Qt.rgba(255, 255, 255, 0.09) : Qt.rgba(255, 255, 255, 0.08)



    Image {

        id: icon

        width: iconWidth

        height: iconHeight

        anchors.left: parent.left

        anchors.leftMargin: 12

        anchors.verticalCenter: parent.verticalCenter

        source: iconSource

        visible: iconSource !== ""

        Component.onCompleted: {

            if (root.svgIcon) {

                sourceSize = Qt.size(width, height)

                asynchronous = false

            }

        }

    }

    

    ColumnLayout {

        anchors.left: icon.right

        anchors.leftMargin: 4

        anchors.verticalCenter: parent.verticalCenter

        spacing: 2

        

        VETextWithTip {

            text: titleText

            font: LVFont.ButtonSemibold11

            color: LVColor.White0_Text_Primary

            visible: titleText !== ""

        }

        

        VETextWithTip {

            text: subtitleText

            font: LVFont.SubtitleRegular10

            color: LVColor.Text_Tertiary

            visible: subtitleText !== ""

        }

    }

    

    LVSVGImage {

        width: 16

        height: 16

        anchors.right: parent.right

        anchors.rightMargin: 10

        anchors.verticalCenter: parent.verticalCenter

        source: "qrc:/VideoShare/resources/cc/open_arrow.svg"

    }

    

    MouseArea {

        id: mouseArea

        hoverEnabled: true

        anchors.fill: parent

        onClicked: {

            if (viewModel) {

                viewModel.openUploadWebsite();

            }

        }

    }

}


