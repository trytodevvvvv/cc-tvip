import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI

import CustomisePopup

LVModalDialog {

    id: root



    property H5PopupWindowViewModel viewModel: H5PopupWindowViewModel{}

    property var webviewMargin: 0

    property var webviewColor: "#FFFFFF"

   

    showCloseBtn: true

    deleteOnClose: false

    enableFixMacBackgroundColor: true

    fixedHeight: viewModel.height

    fixedWidth: viewModel.width

    modality: viewModel.isModal ?  Qt.ApplicationModal : Qt.NonModal

    movable: true

    resizable: false

    visible: false

    title: viewModel.title === "" ? webItem.title : viewModel.title



    interceptClose: true

    onAttemptClose: {

        viewModel.requestClose() 

    }



    Connections {

        target: viewModel



        function onSigCloseWindow() {

            root.realClose()

        }

    }



    function updateTitleWidth() {

        if (titleBar.titleText) {

            // 
