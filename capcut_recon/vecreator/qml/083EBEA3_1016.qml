import QtQuick

import QtQuick.Controls

import GeneralBiz

import FeedFlow

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI

LVWindow{

    id: root



    property DraftTemplateHomeViewModel viewModel: null

    width: 1055

    height: 668

    minimumWidth : 1055

    minimumHeight : 668

    modality: Qt.WindowModal

    resizable: !feedPanel.detailItemVisible

    movable:  !feedPanel.detailItemVisible

    showMaxBtn: (viewModel? viewModel.showMaxBtn : false) && resizable

    showMinBtn: false

    title: FeedFlowUtils.templateTitleString()

    closeOnCtrlW: false



    LVWindow.TitleBar {

        id: titleBar

    }

    

    interceptClose: true // Intercept the closing event and trigger attemptClose

    onAttemptClose: {

        if (viewModel) {

            viewModel.closeToHomeWindow()

        }

        else {

            realClose()

        }

    }



    FeedFlowPanel {

        id: feedPanel

        

        isShowInWindow: true

    }



}


