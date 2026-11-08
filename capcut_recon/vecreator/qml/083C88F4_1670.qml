import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene

import Purchase



import VECreator

import GeneralBizUI

LVWindow {

    id: root

    objectName: "lynxDialog"



    // showCloseBtn: true

    showMaxBtn: false

    showMinBtn: false

    width: viewModel ? viewModel.width : 540

    height: viewModel? viewModel.height : 607

    title: viewModel ? viewModel.title : ""

    property var viewModel: null

    onClosing: {

        viewModel.clean()

    }



    enableFixMacBackgroundColor: true

    resizable: false

    fixedWidth: width

    fixedHeight: height

    modality: Qt.ApplicationModal



    LVWindow.TitleBar {

        id: titleBar

    }

    Item {

        id: contentItem

        anchors.fill: parent

        anchors.topMargin: titleBar.height

        Rectangle {

            width: parent.width

            height: parent.height

            anchors {

                horizontalCenter: parent.horizontalCenter

                bottom: parent.bottom

            }

            color: LVColor.Black1

            Loader {

                visible: active

                active: viewModel !== null

                anchors.fill: parent

                sourceComponent: LynxWebViewItem {

                    id: lynxItem

                    visible: true

                    sourceUrl: viewModel ? viewModel.sourceUrl : ""

                    anchors.fill: parent

                    Component.onCompleted: {

                        viewModel && viewModel.setLynxItem(lynxItem)

                    }

                }

            }



        }

    }

}


