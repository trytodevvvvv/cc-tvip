import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import QtQuick.Layouts

import GeneralBiz

import FusionUI



import VECreator

import WebReview

import HomeScene

Item {

	id: root

    property CCReviewTeamMemberItem viewModel: null

    property CategoryViewModel panelViewModel: null

    property string memberName: viewModel ? viewModel.memberName : ""

    property string coverPath: viewModel ? viewModel.coverPath : ""

    property string uid: viewModel ? viewModel.uid : ""



    RowLayout {

        anchors.fill: parent

        spacing: 6

        Rectangle {

            Layout.preferredWidth: 22

            Layout.preferredHeight: 22

            radius: 11

            color: LVColor.Black0

            EMRoundedImage {

                anchors.fill: parent

                radius: 11

                color: LVColor.Clear

                contentImage: Image {

                    source: root.coverPath

                }

            }

        }



        VETextWithTip {

            Layout.fillWidth: true

            Layout.fillHeight: true

            text: root.memberName

            font: LVFont.ButtonSemibold11

            color: LVColor.Text_Primary

            elide: Text.ElideRight

            verticalAlignment: Qt.AlignVCenter

        }



        LVCheckBox {

            Layout.preferredWidth: 12

            Layout.preferredHeight: 12

            animated: false

            checked: viewModel?.selected ?? false

        }

    }



    MouseArea {

        anchors.fill: parent

        onClicked: {

            panelViewModel?.dragItemClicked(viewModel)

        }

    }

}


