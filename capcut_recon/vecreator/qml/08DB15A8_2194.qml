import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import FunctionPanel

import VECreator



import GeneralBizUI

Item {

    id: root

    readonly property real rowHeight: 22

    readonly property real rowSpacing: 16

    property TCTextEditStyleSettingSubViewModel baseViewModel: null

    property real rightMargin: 12

    property real labelWidth: 70



    width: parent.width

    height: root.rowHeight



    // Hide all menus

    function closePopup() {

        fontComboBox.closePopup()

    }



    Connections {

        target: baseViewModel



        function onFontNameChanged() {

            var fontName = baseViewModel.fontName

            if (fontName !== fontComboBox.selectedText) {

                fontComboBox.selectedText = fontName

            }



            if (baseViewModel.isFontNameMixed()) {

                fontComboBox.isMix = true

            } else {

                fontComboBox.isMix = false

            }

        }       

    }



    Label {

        id: fontLabel

        width: labelWidth

        height: parent.height

        text: i18n.tr("pc_font")

        color: LVColor.Text_Primary

        font: LVFont.ButtonRegular11

        horizontalAlignment: Label.AlignLeft

        verticalAlignment: Label.AlignVCenter



        anchors {

            left: parent.left

            top: parent.top

        }



        elide: Text.ElideRight



        LVToolTip {

            anchors.fill: parent

            visible: parent.truncated

            text: parent.text

        }

    }

    

    // Font list

    VETCFontSpinComboBox {

        id: fontComboBox

        baseViewModel: root.baseViewModel != null ? root.baseViewModel.getVESpinComboBoxViewModel() : null

        Accessible.name: "StyleSettingSubViewFont"

        Text {

            Accessible.description: "StyleSettingSubViewFont"

        }

        popupTextRenderType: Text.NativeRendering

        popupTextPixelSize: 14

        anchors {

            left: fontLabel.right

            verticalCenter: parent.verticalCenter

            right: parent.right

            rightMargin: root.rightMargin

        }

    }

}


