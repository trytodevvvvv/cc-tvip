import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import AIWriter

ColumnLayout {

	id: root

	property int progressValue: 0

	property string mainText: ""



	Item{

		Layout.fillHeight: true

	}



	AnimatedImage {

		Layout.preferredWidth: 50

		Layout.preferredHeight: 50

		Layout.alignment: Qt.AlignHCenter

		asynchronous: true

		cache: true

		playing: root.visible

		smooth: true

		source: "qrc:/MaterialPanel/resource/Text/loading_animation.webp"



		Row {

			anchors.centerIn: parent

			height: 24



			Item {

				height: progressText.height

				width: progressText.width



				Text {

					id: progressText



					anchors.bottom: parent.bottom

					color: LVColor.White00

					text: progressValue

					visible: false



					font {

						pixelSize: 15

						weight: Font.Bold

					}

				}

				Rectangle {

					id: displacement



					anchors.fill: progressText

					visible: false



					gradient: Gradient {

						GradientStop {

							color: "red"

							position: 0.0

						}

						GradientStop {

							color: "black"

							position: 1.0

						}

					}

				}

				// During local development, I found that the bold effect will be gone after adding italics, so here I use Displace to simulate the italics effect.

				Displace {

					anchors.fill: progressText

					displacement: 0.2

					displacementSource: displacement

					source: progressText

				}

			}

			Text {

				anchors.bottom: parent.bottom

                anchors.bottomMargin: 2

				color: LVColor.White00

				text: "%"



				font {

					pixelSize: 8

					weight: Font.Bold

				}

			}

		}

	}

    

    Text {

        Layout.fillWidth: true



        horizontalAlignment: Qt.AlignHCenter

        color: LVColor.White0

        font: LVFont.SubtitleSemibold11

        text: root.mainText

        wrapMode: Text.Wrap

    }

    

	Item{

		Layout.fillHeight: true

	}

}


