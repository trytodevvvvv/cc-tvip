import QtQuick

import FusionUI



LVModalDialog {

    id: draftUploadProgress

    property var viewModel

    property string abortBtnText: i18n.tr("cancel")

    property bool finished: viewModel.uploadFinish

    property string uploadProgress: viewModel.uploadProgress

    signal abort()



    closeOnCtrlW: false

    closeOnEsc: false

    enableFixMacBackgroundColor: LVSystemInfo.isMac || LVSystemInfo.isWin11

    fixedHeight: content.height + 48

    fixedWidth: 168



    onFinishedChanged: {

        if (finished) {

            close();

        }

    }



    Column {

        id: content

        spacing: 16

        width: parent.width

        y: 24



        Item {

            id: loadingLogo

            anchors.horizontalCenter: parent.horizontalCenter

            height: 64

            width: 64



            AnimatedImage {

                anchors.centerIn: parent

                asynchronous: true

                cache: true

                height: CAPCUT ? 64 : 32

                playing: visible

                smooth: true

                source: LVColor.Enable_New_Color_Table ? "qrc:/FusionUI/res/window/new_color_table_globalLoading_en.webp" : LVResouce.LoadingDialogIcon

                width: CAPCUT ? 64 : 44

                sourceSize: Qt.size(width, height)

            }

        }

        Text {

            color: LVColor.Grey2

            font: LVFont.H5Headline16

            horizontalAlignment: Text.AlignHCenter

            text:i18n.tr("shorts_history_process_upploading").arg(draftUploadProgress.uploadProgress)

            visible: text.length > 0

            wrapMode: Text.Wrap



            anchors {

                left: parent.left

                leftMargin: 12

                right: parent.right

                rightMargin: 12

            }

        }

        LVButton {

            anchors.horizontalCenter: parent.horizontalCenter

            text: draftUploadProgress.abortBtnText

            visible: draftUploadProgress.abortBtnText?.length > 0 ? true : false

            width: 120



            onClicked: {

                draftUploadProgress.close();

                draftUploadProgress.abort();

            }

        }

    }

}


