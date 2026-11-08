import QtQuick

import QtQuick.Layouts

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import FusionUI

import HomeScene

import VECreator

import MaterialPanel

import AIModel

import GeneralBiz

import GeneralBizUI





LVModalDialog {

    id: root

    width: 400

    height: 324

    resizable: false

    movable: false



    showMinBtn: false

    showMaxBtn: false

    showCloseBtn: true



    deleteOnClose: true



    defaultColor: LVColor.Fill_Background_Level2

    title: i18n.tr("pc_fashionmodel_action_aigccreate")

    

    property AIModelViewModel viewModel: null



    LVWindow.TitleBar {

        id: titleBar

    }



    Item{

        id: content

        anchors.left: parent.left

        anchors.right: parent.right

        anchors.top: titleBar.bottom

        anchors.bottom: parent.bottom

        anchors.bottomMargin: 20

        anchors.rightMargin: 16

        anchors.leftMargin: 16

        anchors.topMargin: 20



        Text{

            id: describe 

            text: i18n.tr("pc_fashionmodel_desc_aigccreate")

            color: "#FAFBFF"

            font: LVFont.SubtitleMedium14

            anchors.left: parent.left

            anchors.top: parent.top

            anchors.right: parent.right

        }



        VEFlickable{

            id: promotView

            clip: true

            interactive: promot.focus && promot.height > height

            anchors.top: describe.bottom

            anchors.topMargin: 8

            anchors.left: parent.left

            anchors.right: parent.right

            anchors.bottom: generateBtn.top

            anchors.bottomMargin: 16



            TextArea.flickable: TextArea {

                id: promot

                property int maxChars: 800

                width: parent.width

                hoverEnabled: true

                selectByMouse: true   // You can select the mouse

                selectedTextColor: LVColor.Indigo0

                selectionColor: LVColor.White0

                color: LVColor.White0

                verticalAlignment: TextInput.AlignTop

                wrapMode: Text.WordWrap

                background: Rectangle {

                    radius: 8

                    color: Qt.rgba(255,255,255,0.06)

                }

                onTextChanged: {

                    if(promot.length > maxChars){

                        promot.remove(maxChars, promot.length);

                        viewModel.showToast(i18n.ntr("pc_fashionmodel_desc_limit", "", 800).arg(800))

                    }

                    viewModel.generateAIModelPrompt = text

                }

                

                text: viewModel.placeholderText

                PlaceholderText {

                    id: placeholder

                    x: 10

                    y: 5

                    width: promotView.width

                    height: promotView.height

                    textFormat: TextEdit.RichText

                    text: viewModel.placeholderText

                    font: promot.font

                    color: Qt.rgba(229.0 / 255, 233.0 / 255, 250.0 / 255,  0.40)

                    verticalAlignment: promotView.verticalAlignment

                    wrapMode: Text.Wrap

                    visible: !promot.length && !promot.preeditText && (!promot.activeFocus || promot.horizontalAlignment !== Qt.AlignHCenter)

                }

                



                Component.onCompleted: {

                    viewModel.generateAIModelPrompt = text

                }

            }

        }



        AIModelGenerateButton{

            id: generateBtn

            identifier: viewModel.getAIModelT2IVipIdentifier()

            generateEnabled: promot.text != ""

            onGenerateClicked: {

                viewModel.beginGenerateAIModel()

                root.close()

            }

        }

    }

}


