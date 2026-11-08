import QtQuick

import Cover

import VECreator

import FusionUI

Item {

    id: coverMaterialPanelRoot

    anchors.fill: parent

    property MaterialPanelBase viewModel: null



    // Top tab layout

    Item {

        id: topPanelRoot

        anchors {

            top: parent.top

            left: parent.left

            right: parent.right

        }

        height: 54



        visible: viewModel ? viewModel.showTab : true



        Item {

            id: materialTabControlRoot

            anchors {

                fill: parent

                topMargin: 16

                bottomMargin: 16

                leftMargin: 12

                rightMargin: 12

            }

            // Mount MaterialTabControl

        }

    }



    QUIShapeRectangle {

        id: splitLine

        anchors {

            left: parent.left

            right: parent.right

            bottom: bottomPanelRoot.top

        }

        height: 1

        color: LVColor.Transparency_Black_100

    }



    // The following content area layout

    Item {

        id: bottomPanelRoot

        anchors {

            top: topPanelRoot.visible ? topPanelRoot.bottom : parent.top

            bottom: parent.bottom

            left: parent.left

            right: parent.right

        }



        Item {

            id: contentViewRoot

            anchors.fill: parent

            // Mount MaterialContentControl

        }

    }



    Component.onCompleted: {

        console.log("CoverMaterialPanel.qml completed")

        viewModel.loadTabControlView(materialTabControlRoot)

        viewModel.loadContentControlView(contentViewRoot)

        viewModel.OpenTab(viewModel.defultOpenTab())

    }

}


