import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import GeneralBiz

import FusionUI

import HomeScene

import Update



import VECreator

import GeneralBizUI

LVModalDialog {

    id: root

    property var viewModel: null



    deleteOnClose: false

    fixedHeight: 182

    fixedWidth: 352



    Text {

        id: titleText

        anchors.left: parent.left

        anchors.top: parent.top

        anchors.topMargin: 16

        anchors.leftMargin: 16

        color:  LVColor.White0

        font: LVFont.H5Headline16

        height: 22

        text: i18n.tr("link_corporate_identity")

        wrapMode: Text.WrapAnywhere

    }



    Text {

        id: tipText

        anchors.left: parent.left

        anchors.top: titleText.bottom

        anchors.topMargin: 8

        anchors.leftMargin: 16

        color: LVColor.Grey2

        font: LVFont.ButtonRegular11

        height: 16

        text: "Input the enterprise's exclusive binding code, log in to bind identity"

        wrapMode: Text.WrapAnywhere

    }



    VETextEdit2 {

        id: inviteCommand

        anchors.left: parent.left

        anchors.top: tipText.bottom

        anchors.leftMargin: 16

        anchors.topMargin: 8

        clip: true

        editFocus: true

        enabled: true

        maxTextLenth: 100

        width: 320

        placeholderText: ""



        onDoTextChanged: {

            root.contentHeight = titleBar.height + footItem.height + contentItem.height;

        }

        onEditFinished: {

            if (bindingBtn.enabled) {

                bindingBtn.clicked();

            }

        }

    }

    VETextButton {

        id: bindingBtn

        anchors.bottom: parent.bottom

        anchors.bottomMargin: 16

        anchors.right: vePlatform.isOSX() ? parent.right : cancelBtn.left

        anchors.rightMargin: vePlatform.isOSX() ? 16 : 8

        enabled: inviteCommand.length !== 0

        height: 24

        width: 72

        title: "Binding"

        type: VECType.VETextButton_primary



        onClicked: {

            if (viewModel) {

                viewModel.bindingEnterprise(inviteCommand.text);

            }

        }

    }

    VETextButton {

        id: cancelBtn

        anchors.bottom: parent.bottom

        anchors.bottomMargin: 16

        anchors.right: vePlatform.isOSX() ? bindingBtn.left : parent.right

        anchors.rightMargin: vePlatform.isOSX() ? 8 : 16

        height: 24

        width: 72

        title: i18n.tr("cancel")

        type: VECType.VETextButton_secondary1





        onClicked: {

            if (viewModel) {

                viewModel.cancelBinding();

            }

        }

    }

}


