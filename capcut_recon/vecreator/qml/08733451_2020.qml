import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import TimeLine

import Player



import VECreator

import GeneralBizUI

TimelineToolbar {

    id: root



    Item {

        id: currentTemplateDescription

        readonly property real contentWidth: 16 + 4 + invisibleText.contentWidth

        onContentWidthChanged:{

            width = contentWidth;

        }



        visible: !viewModel?.isGlobalTemplate ?? false

        clip: true

        anchors {

            top: parent.top

            bottom:parent.bottom

            horizontalCenter: parent.horizontalCenter

        }

        width: contentWidth



        VEAnimCommonButton {

            width: 16

            height: 16

            enabled: true

            visible: true

            radius: 4

            anchors {

                verticalCenter: parent.verticalCenter

                left: parent.left

            }



            defaultColor: LVColor.Clear

            hoveredBgColor: LVColor.Hover_Btn_Level2

            activedBgColor: LVColor.Black1

            disabledBgColor: LVColor.Clear

            defaultIconSource: "qrc:/TimeLine/resources/Canvas/leftArray.svg"

            disabledIconSource: defaultIconSource

            iconSourceSize: Qt.size(16, 16)



            onClicked: {

                viewModel.switchToGlobalTemplate()

            }

        }

        Text {

            id: draftName

            anchors {

                verticalCenter: parent.verticalCenter

                left: parent.left

                leftMargin: 20

                right: parent.right

            }

            color: LVColor.White0_Text_Primary

            font: LVFont.SubtitleRegular12

            text: i18n.tr("pc_subtitle_template_subtemplate_track_all")

            elide: Text.ElideMiddle

        }

        Text {

            id: invisibleText

            font: draftName.font

            text: draftName.text

            visible: false

        }

    }

}


