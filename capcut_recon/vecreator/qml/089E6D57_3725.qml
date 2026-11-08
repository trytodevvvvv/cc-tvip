import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Shapes

import GeneralBiz

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator

import VipBiz



Item {

    id: root

    required property string pageFrom



    property AIWriteViewModel viewModel: AIWriteViewModel {

        Component.onCompleted: {

            root.viewModel.gridViewModel.pageFrom = pageFrom

			root.viewModel.gridViewModel.collectionView = gridview.collectionView

        }

    }



    onVisibleChanged: {

        if (root.visible && viewModel) {

            viewModel.initDataList();

            viewModel.trackingEntranceAction("show", pageFrom)

        }

    }

    

    AIWriteGuideView {

        id: aiWriteGuideView

        anchors {

            top: parent.top

            topMargin: 12

            left: parent.left

            leftMargin: 12

            right: parent.right

            rightMargin: 12

        }

        viewModel: root.viewModel

		visible: root.viewModel.gridViewModel.itemCount === 0

        

    }

    

    Connections {

        target: aiWriteGuideView



		function onStartBtnClicked() {

			viewModel.newAIWriteItem(pageFrom)

        }

    }



	Item {

		id: aiWriteListPanel

		anchors.fill: parent

		visible: root.viewModel.gridViewModel.itemCount !== 0



        QUIButton {

            id: startBtn

            anchors {

                top: parent.top

                topMargin: 16

                left: parent.left

                leftMargin: 12

            }

            height: 24

            radius: 4

            width: 12 + startBtnIcon.width + 4 + startBtnTitle.width + 12

            antialiasing: true

            

            defaultColor: hovered ? LVColor.White1A : LVColor.Black4

            hoveredMaskColor: LVColor.Clear

            checkedMaskColor: LVColor.Black4



            Image {

                id: startBtnIcon

                width: 14

                height: 14

                sourceSize: Qt.size(14 * 2, 14 * 2)

                source: "qrc:/MaterialPanel/resource/Text/ai_write_add2.svg"

                anchors.verticalCenter: parent.verticalCenter

                anchors.left: parent.left

                anchors.leftMargin: 12

            }

            

            Text {

                id: startBtnTitle

                text: i18n.tr("pc_ai_writer_capition")

                font: LVFont.ButtonRegular11

                color: LVColor.White0_Text_Primary

                anchors.verticalCenter: parent.verticalCenter

                anchors.left: startBtnIcon.right

                anchors.leftMargin: 4

                width: contentWidth

            }

            

            onClicked: {

                viewModel.newAIWriteItem(pageFrom)

            }

        }



        VipIcon {

            anchors {

                right: startBtn.right

                top: startBtn.top

                topMargin: -7.2

            }

            isVip: !(viewModel?.isLimitFree ?? false)

            isLimitFree: viewModel?.isLimitFree ?? false

        }



		// Grid list

		VECollectionView {

			id: gridview

            anchors {

                fill: parent

                topMargin: 56

            }



			baseViewModel: root.viewModel.gridViewModel

			leftMargin: 12

			rightMargin: 12

			bottomMargin: 15

			color: LVColor.Clear

			itemColSpacing: 16

			itemRowSpacing: 16

			itemWidth: 86

			itemHeight: 86

            

			onVisibleChanged: {

				if (viewModel != null && !visible) {

                    console.log("[aiwrite]onVisibleChanged aiwrite")

					viewModel.cancelAllSelectedItem()

				}

			}

		}

	}

}


