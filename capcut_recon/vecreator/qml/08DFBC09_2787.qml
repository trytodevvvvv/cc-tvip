import FusionUI

import MaterialPanel

import QtQuick

import FunctionPanel

import GeneralBiz

import GeneralBizUI

import QtQuick.Controls



LVModalDialog {

    id: root

    property AICloneToneVoiceprintComparisonDialogViewModel viewModel



    fixedWidth: 480

    fixedHeight: 500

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

        }

      

        // recording

        Loader {

            visible: true

            active: true

            anchors.fill: parent

            sourceComponent: AICloneToneRecordView {

                helpContentText: i18n.tr("pc_voice_clone_verify_notice")

                example_subtitle: i18n.tr("pc_translate_record_read")



                onForceClose: {

                    if (root.viewModel) {

                        root.viewModel.close()

                    }

                }



                onRecordResult: (path, prompt_text, record_text) => {

                    if (root.viewModel) {

                        root.viewModel.onRecordSuccess(path, prompt_text)

                    }

                }

                

                onRecordStart:  {

                    if (root.viewModel) {

                        root.viewModel.onRecordStart()

                    }

                }



                scene: AiCloneToneRecordViewModel.SceneVoiceCompare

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

        width: 94

        height: 30

        tips: i18n.tr("pc_processing")

        anchors {

            top: titleBar.bottom

            topMargin: 30

            horizontalCenter : parent.horizontalCenter

        }



        onExitLoading: {

            viewModel.stopCompareVoiceprint()

        }

    }

}


