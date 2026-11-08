import QtQuick

import FusionUI

import MaterialPanel



import VECreator

Item {

    id: root



    property LutImportInfoViewModel baseViewModel: null



    width: CAPCUT ? Math.max(120, contentWidth) : 120

    height: CAPCUT ? Math.max(80, contentHeight) : 80

    property real contentWidth: Math.max(2 * 27 + importBtn.width + 4 + pc_import_luts_text.contentWidth, pc_cdl_support_text.contentWidth + 2 * 12)

    property real contentHeight: (importBtn.height / 2 + 9 + pc_cdl_support_text.contentHeight + 12) * 2



    QUIShapeRectangle {

        anchors.fill: parent

        radius: 8

        color: mouseArea.containsMouse ? LVColor.White0A : LVColor.Alpha2W_White_002

        borderWidth: 1

        borderColor: LVColor.Alpha10W_White_01

        borderStyle: Qt.DashLine

        dashPattern: [1,3]

    }



    Rectangle {

        id: importBtn

        width: 18

        height: 18

        radius: 9

        color: LVColor.Brand_Primary_Default

        anchors {

            left: root.left

            leftMargin: 27

            verticalCenter: root.verticalCenter

        }



        Image {

            source: "qrc:/MaterialPanel/resource/Media/addMedia.svg"

            anchors.centerIn: parent

            width: 18

            height: 18

            sourceSize: Qt.size(width * 2, height * 2)

        }

    }



    Text {

        id: pc_import_luts_text

        font: LVFont.SubtitleRegular12

        text: i18n.tr("pc_import_luts")

        color: LVColor.Text_Primary

        anchors {

            left: importBtn.right

            leftMargin: 4

            verticalCenter: root.verticalCenter

        }

    }

    Text {

        id: pc_cdl_support_text

        font: LVFont.OverlineRegular10

        text: VECContext.copywritingABTest() ? i18n.tr("pc_new_adjust_support"):i18n.tr("pc_cdl_support")

        color: LVColor.Grey1

        wrapMode: Text.Wrap

        width: root.width - 2 * 12

        anchors {

            top: importBtn.bottom

            topMargin: 9

            horizontalCenter: root.horizontalCenter

        }

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true

        onClicked: {

            baseViewModel.clicked(root)

        }

    }

}


