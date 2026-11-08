import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import Qt5Compat.GraphicalEffects



import VECreator

import FusionUI

Rectangle {

    id: root



    property int maxTextLenth : -1

    property bool limitByteLength: false // Is the limit length the limit byte length

    property alias text: textInput.text

    property alias placeholderText: textInput.placeholderText

    property alias enabled: textInput.enabled

    property alias length: textInput.length

    property alias editFocus: textInput.focus

    property alias textInput: textInput



    width: 238

    height: textInput.height + textInput.y*2

    radius: 4

    border.width: 0

    color: LVColor.Fill_Background_Level2



    signal doTextChanged()

    signal editFinished()



    function doForceActiveFocus(){

        textInput.forceActiveFocus();

    }



    TextArea {

        id: textInput



        property string lastAcceptText: ""



        padding: 0

        x: 8

        y: 8

        width: root.width - 2*x

        height: contentHeight < 16 ? 16 : contentHeight



        verticalAlignment: Text.AlignVCenter

        horizontalAlignment: Text.AlignLeft

        wrapMode: Text.WrapAnywhere



        font: LVFont.ButtonRegular11

        color:  LVColor.White0

        selectByMouse: true

        selectedTextColor: LVColor.Black00

        selectionColor: LVColor.White0

        clip: true

        focus: true

        activeFocusOnTab: true

        placeholderText:i18n.tr("pc_test_team_default_name")

        placeholderTextColor:LVColor.Text_Tertiary



        onTextChanged: {

            if(root.maxTextLenth > 0){

                var text = textInput.text

                var hasLineBreak = false

                if(text.search('\n') !== -1){

                    text = text.replace('\n' , '')

                    hasLineBreak = true

                }

                var textLength = 0

                if (limitByteLength) {

                    textLength = unescape(encodeURI(text)).length

                } else {

                    textLength = text.length

                }

                var maxLengeth = root.maxTextLenth



                if (textLength > maxLengeth) {

                    let cursorPos = textInput.cursorPosition



                    textInput.text = lastAcceptText



                    // Restore to original cursor position

                    cursorPos -= (text.length - lastAcceptText.length)

                    textInput.cursorPosition = cursorPos

                }

                else{

                    textInput.text = text

                    lastAcceptText = text

                }

                if (hasLineBreak) {

                    editFinished()

                }

            }



            root.doTextChanged()

        }



        Component.onCompleted: {       

            textInput.cursorPosition = textInput.text.length  // The problem of cursor at the front after the initial loading of the placeholderText for fix

        }



        cursorDelegate: Component {

            Rectangle {

                width: 1

                color: LVColor.Brand_Primary_Default

                visible: textInput.activeFocus

                SequentialAnimation on visible {

                    running: textInput.activeFocus

                    loops: Animation.Infinite

                    NumberAnimation { to: 0; duration: 500 }

                    NumberAnimation { to: 1; duration: 500 }

                }

            }

        }



        MouseArea {

            id: contentMouseArea

            anchors.fill: parent

            hoverEnabled: true

            acceptedButtons: Qt.NoButton

        }

        onActiveFocusChanged: {

            if (activeFocus) {

                textInput.Overlay.overlay.onPressed.connect(checkMouseClick)

                textInput.Overlay.overlay.visible = true

            } else {

                textInput.Overlay.overlay.onPressed.disconnect(checkMouseClick)

            }

        }

        

        function checkMouseClick() {

            if(!contentMouseArea.containsMouse){

                textInput.focus = false

            }

        }



    }

}




