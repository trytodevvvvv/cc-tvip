uimport QtQml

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



    property LynxPopupWindowViewModel viewModel: LynxPopupWindowViewModel{}

    property alias sourceUrl: webItem.sourceUrl

    property var webviewMargin: 0

   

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
