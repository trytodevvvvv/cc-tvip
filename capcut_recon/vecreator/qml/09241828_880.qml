oimport QtQuick

import QtQuick.Controls

import GeneralBiz

import Cover

import MaterialPanel

import GeneralBizUI



import VECreator



import FusionUI



OnlineResourceInfoView {

    id: root

    property CoverTextTemplateInfoViewModel viewModel: null

    property real borderWidth: 1.5

    property color borderColor: LVColor.Brand_Primary_Default

    baseViewModel: viewModel

    importBtnVisible: false

    contentBGColor: "#242424"

    isOpenContentBG: true

    width: 86

    height: 86



    Rectangle {

        id: borderRectangle

        anchors.fill: parent

        border {

            width: root.borderWidth

            color: root.borderColor

        }

        radius: 8

        color: LVColor.Clear

        visible: viewModel ? viewModel.selected : false

    }

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }}


