Dimport QtQml

import QtQuick

import QtQuick.Controls

import GeneralBiz



import VECreator

import GeneralBizUI

import FusionUI

TextInput {

    id: textInput



    property VETextInputViewModel textViewModel: VETextInputViewModel{}



    MouseArea {

        id: textInputMouseArea

        anchors.fill: parent

        hoverEnabled: true

        acceptedButtons: Qt.NoButton

    }



    onActiveFocusChanged: {

        if (textInput.activeFocus) {

            textViewModel.connectToGuiApp()

        } else {

            textViewModel.disconnectToGuiApp()

            textInput.cursorVisible = false

        }

    }



    Connections{

        target: textViewModel

        function onSignalAppMousePressed(){

            textInput.checkMouseClick()

        }

    }



    function checkMouseClick() {

        if(!textInputMouseArea.containsMouse) {

            textInput.focus = false

        }

    }



    cursorDelegate: Component {

        Rectangle {

            height: 20; width: 2; color: LVColor.Brand_Primary_Default; visible: textInput.activeFocus

            SequentialAnimation on visible {running: textInput.activeFocus; loops: Animation.Infinite

                NumberAnimation { to: 0; duration: 500 }

                NumberAnimation { to: 1; duration: 500 }

            }

        }

    }

}




