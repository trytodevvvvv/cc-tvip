import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI

// Control the search box and search button to display

Item {

    id: root

    width: searchEdit.width === 0 ? searchBtn.width : searchEdit.width

    property bool showSearchEdit: false

    property string searchTips: ""

    property string colorModeSvgProvider: "image://modecolor/"



    signal signalCurTextChanged(var strText)

    signal signalTextChangedToSearch(var strText)



    VESingleSearchEdit {

        id: searchEdit

        width: root.showSearchEdit ? 252 : 0

        height: root.height

        opacity: root.showSearchEdit ? 1 : 0

        textRectRadius: 4

        defaultShowText: root.searchTips

        openColorMode: LVColor.Color_Mode !== 0

        onCurTextChanged: {

            root.signalCurTextChanged(curText)

            if(curText == "") {

                textHorizontalAlignment = TextInput.AlignLeft

            }

            else if(needRightAlignment) {

                textHorizontalAlignment = TextInput.AlignRight

            }

            else {

                textHorizontalAlignment = TextInput.AlignLeft

            }

        }



        onSignalExitSearch: {

            root.showSearchEdit = false

        }



        onSignalEditingFinishedWithEmptyInput: {

            root.showSearchEdit = false

        }



        onTextEditingChanged: {

            if(textEditing) {

                console.log("search clicked")

            }

        }



        Behavior on width {

            PropertyAnimation {

                duration: 200

            }

        }

        Behavior on opacity {

            PropertyAnimation {

                duration: 200

            }

        }



        Connections {

            target: searchEdit

            function onSignalEditChangedToSearch(searchText) {

                console.log("onSignalEditChangedToSearch -- ", searchText)

                root.signalTextChangedToSearch(searchText)

            }

        }

    }

    QUIButton {

        id: searchBtn

        visible: true

        width: 20

        height: 20

        radius: 4

        scale: root.showSearchEdit ? 0 : 1

        defaultColor: hovered ? LVColor.White1A : LVColor.Fill_TransParency_Block

        hoveredMaskColor: LVColor.Clear

        checkedMaskColor: LVColor.Fill_TransParency_Block

        defaultIconSource: colorModeSvgProvider + "qrc:/HomeScene/resources/search_icon.svg"

        activedIconSource: colorModeSvgProvider + "qrc:/HomeScene/resources/search_icon.svg"

        iconSourceSize: Qt.size(width, height)

        imageAsynchronous:true

        onClicked: {

            console.log("searBtn Clicked")

            root.showSearchEdit = true

            searchEdit.setDefaultEditingState()

        }

        Behavior on scale {

            PropertyAnimation {

                duration: 300

            }

        }

    }

}
