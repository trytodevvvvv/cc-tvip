import QtQuick

import GeneralBiz

import GeneralBizUI



import VECreator



import FusionUI



Rectangle {

    id: root



    width: showInCover ? 16 : 20

    height: showInCover ? 16 : 20

    radius: 4

    color: viewModel ? viewModel.color : ""

    border.width: isSelected ? 2 : 0

    border.color: LVColor.Brand_Primary_Default

    

    property bool showInCover: false

    property bool isSelected: false

    property VEColorComboBoxItemViewModel viewModel: null



    Image {

        width: 12

        height: 12

        anchors.centerIn: parent

        source: "qrc:/Cover/CoverResources/null.svg"

        sourceSize: Qt.size(width*2, height*2)

        visible: viewModel ? (viewModel.color === "" ? true : false) : false

    }

    

    MouseArea{

        anchors.fill: parent

        hoverEnabled: true



        onClicked: {

            if (viewModel) {

                viewModel.clicked()

            }

        }

    }

}


