import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FeedFlow

import FusionUI

import FunctionPanel



import VECreator

PanelSettingCommonViewContentItem {

    id: root

    

    property var viewModel: DraftInspectorVideoInTemplateDefaultViewModel{}



    Item {

        id: textEditUnsupportedView

        

        width: 168

        height: 114

        

        visible: true



        anchors {

            centerIn: parent

        }



        LVSVGImage {

            anchors {

                top: parent.top

                horizontalCenter: parent.horizontalCenter

            }

            source: "qrc:/FunctionPanel/resources/draftTemplateDefaultViewText.svg"

            width: 140

            height: 80

        }



        Text {

            anchors {

                left: parent.left

                right: parent.right

                bottom: parent.bottom

            }

            height: 18

            text: i18n.tr("pc_template_editor_replace_example_material")

            color: LVColor.Grey3

            font: LVFont.SubtitleRegular12

            horizontalAlignment: Text.AlignHCenter

        }

    }

}


