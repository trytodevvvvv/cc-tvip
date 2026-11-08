&import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HelpDialog

import GeneralBizUI



import MaterialPanel

import VECreator

import TimeLine



LVModalDialog {

    id: root

    interceptClose: true

    //fixedHeight: 253

    fixedHeight: 341

    fixedWidth: 407

    //modality: Qt.ApplicationModal

    // Set as non-modal window

    modality: Qt.NonModal



    flags: Qt.Window | Qt.WindowDoesNotAcceptFocus | Qt.Tool



    showMinBtn: false

    showCloseBtn: true

    movable: true

    resizable: false

    makeParentWindowDark: false

    title: i18n.tr("pc_graph_preset")



    property bool notLoginWindowShowed: false

    property int flickableMaxHeight: Screen.desktopAvailableHeight - 146

    property  KeyFramePresetWindowModel  viewModel: null

    property SegmentKeyFramePresetViewModel presetViewModel: viewModel.getPresetViewModel()

    LVWindow.TitleBar {

        id: titleBar

    }



    onVisibleChanged: {

        maskingContainer.init()

    }



    Item {

    

        clip: true

        opacity: presetViewModel.enabled ? 1 : 0.3



        anchors {

            bottomMargin: 16

            fill: parent

            leftMargin: 16

            rightMargin: 16

            topMargin: titleBar.height + 16

        }



        QUIShapeRectangle {

            id: maskingContainer

            width: parent.width

            height: gridView.realContentHeight

            anchors.fill: parent



            VECollectionView {

                interactive: false

                acceptMouseWheel: true

                id: gridView

                anchors.fill: parent

                baseViewModel: root.presetViewModel

                color: LVColor.Fill_Background_Level3

                clip: true

                itemWidth: 62

                itemHeight: 80

                itemRowSpacing: 12

                itemColSpacing: 16

                enableChangeInteractive: false



                Component.onCompleted: {

                    if (baseViewModel) {

                        baseViewModel.collectionView = gridView.collectionView

                    }

                }



                onVisibleChanged: {

                    if (visible) {

                        presetViewModel.movingSelectedItemToVisualArea()

                    }

                }

            }



            LoadTipPanel {

                id: loadingImage

                anchors.fill: parent

                anchors.topMargin: filledContainer.y

                visible: presetViewModel && (presetViewModel.loadStatus === VEEffectCollectionViewModel.Loading || presetViewModel.loadStatus === VEEffectCollectionViewModel.LoadError)

                isLoading: presetViewModel && presetViewModel.loadStatus === VEEffectCollectionViewModel.Loading



                anchors.centerIn: parent

                onSignalRetry: {

                    maskingContainer.init()

                }

            }



            onVisibleChanged: {

                maskingContainer.init()

            }



            function init() {

                if(visible && presetViewModel){

                    presetViewModel.getTabData()

                }

            }

        }

    }



    onAttemptClose: {

         root.realClose()

    }

}


