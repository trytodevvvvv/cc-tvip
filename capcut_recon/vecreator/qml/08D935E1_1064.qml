'import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FusionUI

import FeedFlow

import FunctionPanel

import VECreator



import GeneralBizUI

PanelSettingCommonViewContentItem {

    id: root



    Item {

        anchors.fill: parent



        // Sub-template management

        TCDraftInspectorCaptionTap {

            id:draftInspectorCaptionTap

            anchors {

                top: parent.top

                left: parent.left

                right: parent.right

            }

        }



        QUIShapeRectangle {

            color: LVColor.Black1_BG_Level3

            leftBottomRadius: 8

            rightBottomRadius: 8



            anchors {

                top: draftInspectorCaptionTap.bottom

                left: parent.left

                right: parent.right

                bottom: parent.bottom

            }

            

            // Object of action

            TCDraftInspectorCaptionTarget {

                anchors.fill: parent

            }

        }

    }

}


