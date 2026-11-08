import QtQuick

import QtQuick.Layouts

import FusionUI

import VECreator



LVModalDialog {

    id: root

    default property alias items: layout.data



    fixedHeight: layout.implicitHeight

    fixedWidth: 338

    resizable: false

    showCloseBtn: false

    showMinBtn: false



    signal closeClicked



    Image {

        height: 22

        source: "qrc:/Purchase/PurchaseResources/close.svg"

        sourceSize: Qt.size(width, height)

        width: 22



        Component.onCompleted: {

            helper.addTitleBarExcludeItem(this);

        }



        anchors {

            right: parent.right

            rightMargin: 10

            top: parent.top

            topMargin: 10

        }

        MouseArea {

            anchors.fill: parent



            onClicked: {

                root.closeClicked();

                root.close();

            }

        }

    }

    GridLayout {

        id: layout

        anchors.fill: parent

    }

}


