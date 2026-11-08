`import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import FusionUI

import TimeLine

import FunctionPanel



import GeneralBiz

import VECreator

import Purchase

import GeneralBizUI

LVWindow {

    id: root

    property bool _q_macAlwaysShowToolWindow: true // /< Set Qt::WA_MacAlwaysShowToolWindow



    property var viewModel: null



    deleteOnClose: false

    height: 329

    width: 332

    flags: LVSystemInfo.isMac ? Qt.Tool : Qt.Window

    modality: LVSystemInfo.isMobile ? Qt.WindowModal : Qt.NonModal

    movable: true

    resizable: true

    showMinBtn: false

    showMaxBtn: false

    title: i18n.tr("pc_caption_menu_keyword_type")

    visible: false

    defaultColor: LVColor.Fill_Background_Level3



    Component.onCompleted: {

        // Set mainWindow as parent window

        helper.setParentWindow(appContext.mainWindow)

        console.log("RecordDialog onCompleted", this, appContext.mainWindow);

    }



    onClosing: {

        if (viewModel) {

            viewModel.close();

        }

    }



    LVWindow.TitleBar {

        id: titleBar

    }



    Rectangle {

        color: LVColor.Clear

        anchors.fill: parent

        border.width: 1

        border.color: LVColor.White0A

        radius: 8

        visible: LVSystemInfo.isMac

    }

    DraftInspectorTextHighlightStyle {

        objectName: "highlight_style_object"

        isRefactorEnable: true

        anchors {

            top: titleBar.bottom

            left: parent.left

            right: parent.right

            bottom: parent.bottom

        }

    }

}


