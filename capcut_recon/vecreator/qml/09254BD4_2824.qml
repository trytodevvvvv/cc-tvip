import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

import TemplatePublish

LVWindow {

	id: root



	property TemplatePublishViewModel viewModel: null



	minimumWidth : 1055

    minimumHeight : 668

	showMaxBtn: LVSystemInfo.isWin  // When maximizing full screen on Mac, there are other pop-ups that appear wrong, so it is better not to maximize full screen.

	resizable: true

	color: LVColor.Black0B_BG_Level2

	title: i18n.tr(CAPCUT ? "pc_template_cut_same_model" : "pc_post_template")



	LVWindow.TitleBar {

        id: titleBar

    }



	interceptClose: true

	onAttemptClose: {

		viewModel.onClose()

		root.realClose()

	}

    

    Component {

        id: toastComp

        LVToast {

            x: root.x + root.width/2 - width/2

            y: root.y

        }

    }

    function showToast(message) {

        let win = toastComp.createObject(root)

        win.toastText = message

        win.state = "Shown"

    }



	Item {

		id: body

		anchors {

			top: parent.top

			topMargin: 36

			left: parent.left

            right: parent.right

            bottom: parent.bottom

		}



		Item {

			id: container

			anchors {

				top: parent.top

				topMargin: 8

				left: parent.left

				leftMargin: 8

				right: parent.right

				rightMargin: 8

				bottom: buttonList.top

				bottomMargin: 8

			}

			Component.onCompleted: {

				viewModel.initContainerItem(container)

			}

		}



		Item {

			id: buttonList

			anchors {

				bottom: parent.bottom

				bottomMargin: 8

				left: parent.left

				leftMargin: 8

				right: parent.right

				rightMargin: 8

			}



			height: 22



            LVButton {

                id: nextBtn

                anchors {

                    right: parent.right

                    verticalCenter: parent.verticalCenter

                }

                enabled: viewModel.allSegmentsReplaceable

                text: {

					if (CAPCUT) {

						return i18n.tr("pc_template_next_step")

					} else {

						if (viewModel?.isSpaceTemplate) {

							return i18n.tr("pc_cloud_template_release_main_button")

						} else {

							return i18n.tr("pc_next_step_n")

						}

					}

				}

                width: implicitWidth

                height: 22

                primary: true

                onClicked: {

                    viewModel.onNextClicked()

                }

            }

            MouseArea {

                hoverEnabled:true

                propagateComposedEvents: true

                enabled: !nextBtn.enabled

                anchors.fill: nextBtn

                onClicked: {

                    root.showToast(i18n.tr(CAPCUT ? "pc_template_template_one_replace" : "pc_template_need_replace_material"))

                }

            }

		}

	}

}


