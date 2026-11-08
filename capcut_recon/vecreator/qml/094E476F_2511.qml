import QtQuick

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import account_service

import GeneralBizUI

QUIShapeRectangle {

    id : root

    property HomePageTeamTabViewModel tabViewModel: null

    anchors {

        fill: parent

    }



    onTabViewModelChanged: {

        if (tabViewModel != null) {

            tabViewModel.setSubInspectorContentView(inspector)

        }

    }



    QUIShapeRectangle {

        id: inspector

        visible: CAPCUT || AccountQmlContext.isLogin

        anchors.fill: parent

    }



    QUIShapeRectangle {

        id: unLoginMainContent

        visible: !CAPCUT && !AccountQmlContext.isLogin

        anchors {

            fill: parent

            topMargin: 90

            leftMargin: 90

        }



        Loader {

            id: unLoginAnimation

            anchors {

                bottom: sloganText.top

                horizontalCenter: loginBtn.horizontalCenter

            }

            asynchronous: true

        }



        Text {

            id: sloganText

            text: i18n.tr("pc_remember_create_instantly")

            color: LVColor.Text_Primary

            font: LVFont.H4Headline20

            anchors {

                horizontalCenter: loginBtn.horizontalCenter

                bottom: info.top

                bottomMargin: 8

            }

        }

        Text {

            id: info

            text: i18n.tr("pc_log_in_view_groups_rights")

            color: LVColor.Grey1

            font: LVFont.SubtitleRegular12

            anchors.horizontalCenter: loginBtn.horizontalCenter

            anchors.bottom: loginBtn.top

            anchors.bottomMargin: 16

        }



        VETextButton {

            id: loginBtn

            type: VECType.VETextButton_primary

            width: 108

            height: 28

            anchors {

                left: parent.left

                leftMargin: 240

                top: parent.top

                topMargin: 374

            }

            title: i18n.tr("pc_click_sign")

            onClicked: {

                AccountQmlContext.login(LoginEntranceType.CloudSpace)

            }

        }

        onVisibleChanged: {

            if (visible && !vePlatform.isDebug()) {

                unLoginAnimation.source = "qrc:/HomeScene/Views/HomePageNotLoginAnimation.qml"

            }

            else

                unLoginAnimation.source = ""

        }

    }



}


