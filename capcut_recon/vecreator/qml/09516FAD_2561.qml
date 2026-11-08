import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import GeneralBizUI

Item {

    id: root



    property real diskValue: 0  // Disc ratio, 0-100

    property string capacityValue: "0"  // Enter box value

    property int capacityLevel: 1  // Pull down box value

    property var capacityLevels: ["MB", "GB", "TB"]  // drop-down box list

    property alias capacityEdit: capacityEdit  // Transmission input box is used to set the corresponding valid and tips when the maximum space is exceeded.



    function checkCapacityInputValid(text) {

        if (!/^\d+$/.test(text)) {

            capacityEdit.tips = "illegal character";

            return false;

        } else {

            capacityEdit.tips = "";

            return true;

        }

    }

    onCapacityValueChanged: {

        capacityEdit.text = capacityValue

    }



    HomePageCloudDiskInfo {

        id: cloudDiskInfoCanvas

        anchors {

            top: parent.top

            left: parent.left

        }

        currentValue: root.diskValue

        width: 48

        height: 48

    }



    Text {

        id: capacityText

        text: i18n.tr("pc_cloud_allow_max")

        font: LVFont.ButtonRegular11

        color: LVColor.Text_Primary

        anchors {

            top: cloudDiskInfoCanvas.top

            left: cloudDiskInfoCanvas.right

            leftMargin: 12

        }

    }



    EnterpriseTextInputWithErrorTips {

        id: capacityEdit

        text: root.capacityValue

        anchors {

            top: capacityText.bottom

            topMargin: 8

            left: capacityText.left

            right: parent.right

        }

        onInputTextChanged: {

            var temp = text;



		    let re = RegExp(/[^\d]/, 'g')

		    if (temp.search(re) !== -1) {

			    temp = temp.replace(re , '')

		    }



		    capacityEdit.text = temp

            root.capacityValue = temp;

        }

    }



    VEComboBox {

        id: level

        backgroundColor: LVColor.Black2

        textColor: LVColor.Grey3

        displayHAlignment: Qt.AlignLeft

        width: 48

        height: 22

        items: root.capacityLevels

        selectedIndex: root.capacityLevel

        anchors {

            right: capacityEdit.right

            rightMargin: 8

            top: capacityEdit.top

            topMargin: 5

        }

        onSelectIndexChanged: {

            root.capacityLevel = selectedIndex;

        }

    }

}


