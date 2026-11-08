import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import MaterialPanel

import GeneralBizUI

import FusionUI



import VECreator

import TextEditor





OnlineResourceInfoView {

    id:root

    property TextEditorMoreTextTemplateInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 86

    height: 86

    isOpenContentBG: true

    contentBGColor: "#242424"

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

    ColumnLayout {

        id: contentLayout

        spacing: 4

        anchors.centerIn: parent

        Image {

            source: "qrc:/TextEditor/resources/open_panel.svg"

            sourceSize: Qt.size(20, 20)

            width: 20

            height: width

        }

        Text {

            text: i18n.tr("all_pc")

            color: "#FFFFFF"

            font: LVFont.ButtonRegular11

        }

    }

}


