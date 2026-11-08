import QtQuick

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import GeneralBizUI

QUIShapeRectangle {

    id : root

    anchors.fill: parent



    property HomePageCloudTeamInspectorViewModel viewModel: null



    QUIShapeRectangle {

        width: parent.width

        height: 338

        anchors.verticalCenter: parent.verticalCenter



        Image {

            id: createJoinAnimation

            width: 240

            height: 240

            smooth: true

            source: "qrc:/HomeScene/resources/teamcloudcreatejoin.svg"

            sourceSize: Qt.size(width, height)

            anchors {

                bottom: sloganText.top

                horizontalCenter: operatorBtn.horizontalCenter

            }

            asynchronous: true

        }



        Text {

            id: sloganText

            text: i18n.tr("pc_cloud_cor_share")

            color: LVColor.Text_Primary

            font: LVFont.H4Headline20

            anchors {

                horizontalCenter: operatorBtn.horizontalCenter

                bottom: operatorBtn.top

                bottomMargin: 16 // 8

            }

        }



        VETextButton {

            id: operatorBtn

            type: VECType.VETextButton_primary

            width: 108

            height: 28

            anchors {

                horizontalCenter: parent.horizontalCenter

                bottom: parent.bottom

            }

            title: i18n.tr("pc_space_creat")

            onClicked: {

                if(viewModel){

                    viewModel.createTeamTriggered()

                }

            }

        }

    }

}


