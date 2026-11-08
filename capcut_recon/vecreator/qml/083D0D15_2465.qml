import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import Material



import VECreator

import VipBiz



QUIShapeRectangle {

    id: root

    width: 184

    height: 27

    color: LVColor.Clear

    //property VESpinComboBoxTitleViewModel viewModel: null

    property VETabEffectGridModel viewModel: null

    property int titleLeftMargin: 20



    RowLayout {

        id: titleRow

        height: 18

        anchors {

            top: root.top

            topMargin: 8

            left: root.left

            leftMargin: titleLeftMargin

            right: parent.right

            rightMargin: 4

        }

        Text {

            id: title

            text: viewModel ? viewModel.title : ""

            color: LVColor.Grey1

            font: LVFont.OverlineRegular10

            elide: Text.ElideMiddle

            textFormat: Text.PlainText

            verticalAlignment: Text.AlignVCenter

            Layout.fillWidth: true

            Layout.fillHeight: true

            Layout.maximumWidth: implicitWidth + 2

        }

        

        TeamsIcon {

            id: teamsIcon

            visible: viewModel?.isGroupVip ?? false

            Layout.leftMargin: 4

        }

        Image {

            id: buttonImage

            visible: viewModel?.supportFoldStatus ?? false

            Layout.leftMargin: 4

            Layout.preferredWidth: 8

            Layout.preferredHeight: 8

            sourceSize.width: width

            sourceSize.height: height

            source: viewModel?.foldStatus ?? false ? "qrc:/GeneralBizUI/resources/controls/combobox/upBtn.svg" : "qrc:/GeneralBizUI/resources/controls/combobox/dnBtn.svg"

        }

        Item {

            Layout.fillWidth: true

            Layout.fillHeight: true

        }

    }



    Rectangle {

        id: detail

        color: LVColor.Alpha10W

        height: 1

        anchors {

            left: root.left

            right: root.right

            bottom: root.bottom

        }

    }



    MouseArea{

        anchors.fill: parent

        hoverEnabled: true



        onEntered: {

            if(viewModel)

            {

                viewModel.titleEnter()

            }

        }

        onClicked: {

            if(viewModel?.supportFoldStatus ?? false)

            {

                viewModel.foldStatus = !viewModel.foldStatus

            }

        }

    }



}


