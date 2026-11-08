import QtQuick

import Player

import VECreator

import SceneManager



Item {

    id: root



    signal messageGuideVisibleChanged(bool messageGuideVisible)

    signal mousePositionChanged()

    signal mousePressedChanged(bool pressed)

    signal vipUseGuideViewed()

    signal returnBtnClicked()



    property var blockDialog: null // VEPlayerViewModel.blockDialog

    property bool isBlockOnlyShowCursor: false // VEPlayerViewModel.blockDialog !== null

    property color color

    required property var helper



    property alias item: windowTitleBarLoader.item



    Loader {

        id: windowTitleBarLoader

        active: true

        asynchronous: true

        height: 36



        anchors {

            left: parent.left

            right: parent.right

            rightMargin: -6

            top: parent.top

        }



        sourceComponent: Component {

            MainWindowStyleTitleBar {

                anchors.fill: parent

                color: root.color

                helper: root.helper



                onMessageGuideVisibleChanged: root.messageGuideVisibleChanged(messageGuideVisible)

                onMousePositionChanged: root.mousePositionChanged()

                onMousePressedChanged: root.mousePressedChanged(pressed)

                onVipUseGuideViewed: root.vipUseGuideViewed()

                onReturnBtnClicked: root.returnBtnClicked()



                Rectangle {

                    anchors.fill: parent

                    color: "black"

                    opacity: 0.7

                    visible: root.isBlockOnlyShowCursor

                    z: 1



                    MouseArea {

                        acceptedButtons: Qt.AllButtons

                        anchors.fill: parent

                        hoverEnabled: true



                        onClicked: {

                            blockDialog.showNoShortcutToast();

                        }

                    }

                }

            }

        }

    }

}


