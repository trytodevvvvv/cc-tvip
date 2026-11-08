import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

QUIShapeRectangle {

    id: root

    anchors.fill: parent

    visible: false

    property EnterpriseManagementInspectorViewModel viewModel: EnterpriseManagementInspectorViewModel{}



    StackLayout {

        id: stackLayout

        anchors {

            fill: parent

            topMargin: 46

        }



        currentIndex: 0



        EnterpriseManagementInfoPage {

            viewModel: root.viewModel

            Layout.fillWidth: true

            Layout.fillHeight: true

        }

    }

}


