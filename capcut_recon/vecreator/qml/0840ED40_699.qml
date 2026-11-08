import QtQuick

import QtQuick.Layouts



import VECreator

import GeneralBizUI

import FusionUI

RowLayout {

   spacing: 4

   property bool isMix: false

   property alias checked: button.checked

   property alias checkable: button.checkable

   signal clicked()

      Text {

         Layout.alignment: Qt.AlignVCenter

         id: mixTips

         visible: isMix

         text: i18n.tr("multiple_values")

         font: LVFont.ButtonRegular11

         color: LVColor.Text_Tertiary

      }

   VESwitchButton {

       id: button

       Layout.alignment: Qt.AlignVCenter

       Layout.preferredWidth: 36

       Layout.preferredHeight: 16

       onClicked: parent.clicked()

   }

}


