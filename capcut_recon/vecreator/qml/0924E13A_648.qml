import QtQuick

import QtQuick.Layouts

import Cover

import FusionUI



import VECreator

QUIShapeRectangle {

    id: root

    radius: 4

    color: LVColor.Black4

    anchors.fill: parent

    property MaterialTabControlViewModel viewModel: MaterialTabControlViewModel {}



    RowLayout {

        id: tabLayout

        anchors {

            left: parent.left

            verticalCenter: parent.verticalCenter

        }

        width: root.width //244 * 2

        spacing: 0

        Component.onCompleted: {

            console.log("MaterialTabControl.qml completed")

            viewModel.loadTabs(tabLayout)

        }

    }

}


