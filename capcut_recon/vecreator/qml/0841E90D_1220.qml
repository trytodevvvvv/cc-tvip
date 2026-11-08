import QtQuick

import QtQuick.Controls

import VECreator

import FusionUI



Item {

    id: root

    

    //size

    property int topMargin: 16

    property int leftMargin: 0

    property int rightMargin: 12

    property int dataHeight: contentContainer.item.height

    

    //content view

    property alias contentView: contentContainer.sourceComponent

    property alias item: contentContainer.item

    property alias loaderAsynchronous: contentContainer.asynchronous

    

    // Internal self-calculation height

    height: visible ? (topMargin + dataHeight) : 0



    

    onVisibleChanged: {

        console.log("visible: ", visible)

    }

    

    anchors {

        left: parent.left

        right: parent.right

        topMargin: 0

    }

    

    Loader {

        id: contentContainer

        

        anchors {

            top: parent.top

            left: parent.left

            right: parent.right

            topMargin: root.topMargin

            leftMargin: root.leftMargin

            rightMargin: root.rightMargin

        }

        asynchronous: false

        

        onLoaded: {

            //root.visible = contentContainer.item.visible

        }

    }

}


