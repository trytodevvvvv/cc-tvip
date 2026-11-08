import FusionUI

import MaterialPanel

import QtQuick

import FunctionPanel

import GeneralBiz

import GeneralBizUI

import QtQuick.Controls



LVModalDialog {

    id: root

    property VoiceCompareRecordDialogViewModel viewModel



    fixedWidth: 480

    fixedHeight: 560

    resizable: false

    showMinBtn: false

    showCloseBtn: true

    title:  i18n.tr("pc_translate_voice_identify")

    color: LVColor.Black0

    deleteOnClose: true

    interceptClose: true

    closeOnCtrlW: false



    // When closed, a secondary confirmation is required

    onAttemptClose: {

        viewModel.close()

    }

    

    Connections {

        target: viewModel



        function onClose() {

            root.realClose()

        }

        

        function onIsDetectingChanged() {

            if (viewModel.isDetecting) {

                root.darken()

            } else {

                root.cancelDarken()

            }

        }

    }

    

    Item {

        id: contentItem

        anchors.fill: parent

        anchors.topMargin: titleBar.height



        // Background image

        Image {

            source: "qrc:/FunctionPanel/resources/Text/AICloneTone/Bg.png"

            width: parent.width

            height: parent.height

        }

      

        // recording

        Loader {

            visible: true

            active: true

            anchors.fill: parent

            sourceComponent: RecordAudioView {

                helpContent: i18n.tr("pc_voice_clone_verify_notice")    // Please note that the uploaded audio must come from you or have obtained legal authorization and comply with the "Purchase and Ying" AI Function Usage Specifications"

                readingTextTitle: i18n.tr("pc_translate_record_read")   // After clicking to record, read the following text

                readText: viewModel.readText       // I promise that the audio content I provide is from myself and that I will be responsible for the content I create

                recordViewModel: RecordAudioViewModel {}



                Connections {

                    target: recordViewModel



                    function onClose() {

                        if (root.viewModel) {

                            root.viewModel.close()

                        }

                    }



                    function onSigRecordResult(path, prompt_text, record_text) {

                        if (root.viewModel) {

                            root.viewModel.onRecordSuccess(path, prompt_text)

                        }

                    }



                    function onSigRecordStartBtnClicked() {

                        if (root.viewModel) {

                            root.viewModel.onRecordStart()

                        }

                    }

                }

            }

        }

    }



    LVWindow.TitleBar {

        id: titleBar

    }



    LoadingTip {

        z: root.darkMask.z + 1

        id: loadingTip

        visible: viewModel.isDetecting

        height: 30

        tips: i18n.tr("pc_processing")

        anchors {

            top: titleBar.bottom

            topMargin: 30

            horizontalCenter : parent.horizontalCenter

        }



        onExitLoading: {

            viewModel.stopLoading()

        }

    }

}


