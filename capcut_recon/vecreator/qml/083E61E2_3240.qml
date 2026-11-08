import QtQuick

import QtQuick.Layouts

import FusionUI



LVModalDialog {

    id: modalDialog



    showCloseBtn: true



    property string mainTitle: i18n.tr("pc_cloud_template_release_group_button_svip")

    property bool confirmOnPressEnter: true

    // When confirmedClose is true, window closing will not trigger cancelBtnClicked signal

    property bool confirmedClose: false



    // When the user presses the cancel button or any other situation causes the window to close, the cancelBtnClicked signal is sent

    signal cancelBtnClicked

    // When the user presses the OK button, a confirmBtnClicked signal will be sent

    signal confirmBtnClicked



    fixedHeight: 166

    fixedWidth: 338



    onAttemptClose: {

        // If the code blocks the closure, the cancel button will be automatically pressed when the user tries to close.

        if (!confirmedClose) {

            confirmedClose = true;

            modalDialog.cancelBtnClicked();

        }

    }

    onClosing: {

        if (!confirmedClose) {

            modalDialog.cancelBtnClicked();

        }

        // The window may not be destructed, so it needs to be restored to false

        confirmedClose = false;

    }

    

    Item {

        id: contentItem

        anchors.fill: parent



        Text {

            id: titleText

            color: LVColor.White0

            font: LVFont.H5Headline16

            maximumLineCount: 4

            text: i18n.tr("pc_cloud_template_release_group_button_svip")

            height: visible ? implicitHeight : 0

            wrapMode: Text.Wrap



            anchors {

                left: parent.left

                margins: 24

                right: parent.right

                top: parent.top

            }

        }

        Text {

            id: subTitleText

            color: LVColor.Grey2

            font: LVFont.ButtonRegular11

            maximumLineCount: 8

            text: i18n.tr("pc_cloud_template_create_group_svip_note")

            width: 290

            wrapMode: Text.Wrap

            textFormat: Text.PlainText



            anchors {

                top: titleText.bottom

                left: parent.left

                leftMargin: 24

                right: parent.right

                rightMargin: 24

                topMargin: 8

            }

        }

        

        LVButton {

            id: confirmBtn

            text: i18n.tr("pc_cloud_template_create_svip_button")

            Layout.fillWidth: true

            isVip: true

            height: 28

            normalBackgroundColor: "#2E7FF9"

            pressedBackgroundColor: "#2E7FF9"



            anchors {

                bottom: parent.bottom

                left: parent.left

                margins: 24

                right: parent.right

            }

            onClicked: {

                modalDialog.confirmedClose = true;

                modalDialog.close();

                modalDialog.confirmBtnClicked();

            }

        }

    }

    Shortcut {

        enabled: modalDialog.confirmOnPressEnter

        sequences: ["enter", "return"]



        onActivated: {

            confirmBtn.clicked();

        }

    }

}


