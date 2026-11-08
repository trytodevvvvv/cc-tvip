import QtQuick

import QtQuick.Controls

import FusionUI

import VECreator

import GeneralBizUI



// There are multiple text input boxes in the text, some similarities

// So extract it to improve reusability

TextArea {

    id: root



    property bool showMenu: false



    KeyNavigation.priority: KeyNavigation.BeforeItem

    KeyNavigation.tab: root

    bottomPadding: 0

    color: LVColor.Grey6

    font: LVFont.SubtitleRegular13

    leftPadding: 0

    persistentSelection: true

    placeholderTextColor: LVColor.Grey0

    rightPadding: 10

    selectByMouse: true

    selectedTextColor: LVColor.Indigo0

    selectionColor: LVColor.White2

    topPadding: 0

    wrapMode: Text.NoWrap

    focus: true

    property string userPlaceholderText: ""



    cursorDelegate: Component {

        Rectangle {

            clip: true

            color: LVColor.Brand_Primary_Default

            visible: root.activeFocus

            width: 1



            SequentialAnimation on opacity  {

                loops: Animation.Infinite

                running: root.activeFocus



                NumberAnimation {

                    duration: 500

                    to: 0

                }

                NumberAnimation {

                    duration: 500

                    to: 1

                }

            }

        }

    }



    MouseArea {

        id: textAreaMouseArea



        acceptedButtons: Qt.RightButton

        anchors.fill: parent

        cursorShape: Qt.IBeamCursor

        hoverEnabled: true



        onClicked: {

            if (mouse.button === Qt.RightButton) {

                rightMenu.editControl = root;

                rightMenu.popup();

            }

        }

    }

    VEEditMenu {

        id: rightMenu



        defaultAction: true



        onVisibleChanged: {

            if (!visible) {

                rightMenu.editControl = null;

                root.forceActiveFocus(Qt.MouseFocusReason);

                root.focus = true;

            }

        }

    }



    Text {

        anchors.fill: parent

        color: LVColor.Grey0

        text: root.userPlaceholderText

        visible: root.text.length == 0 && !root.inputMethodComposing

        wrapMode: Text.Wrap

        font: LVFont.SubtitleRegular13

    }

}


