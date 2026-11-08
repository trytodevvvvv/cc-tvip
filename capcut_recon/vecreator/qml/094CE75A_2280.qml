import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

import account_service

import GeneralBizUI

QUIShapeRectangle {

    id: root



    Item{

        height: 338

        width: parent.width

        anchors.centerIn: parent

        Loader {

            id: unLoginAnimation

            anchors {

                bottom: sloganText.top

                horizontalCenter: loginBtn.horizontalCenter

            }

            asynchronous: true

            source: "qrc:/HomeScene/Views/HomePageNotLoginAnimation.qml"

        }



        // Log in now and upload drafts to get 10 GB free cloud space

        Text {

            id: sloganText

            text: CAPCUT ? i18n.tr("pc_storage_update_guide") 

                         : i18n.tr("pc_remember_create_instantly")

            color: LVColor.Text_Primary

            font: LVFont.H4Headline20

            anchors {

                horizontalCenter: loginBtn.horizontalCenter

                bottom: info.top

                bottomMargin: 8

            }

            wrapMode: Text.WordWrap

            width: parent.width - 32

            horizontalAlignment: Text.AlignHCenter

        }

        Text {

            id: info

            text: CAPCUT ? i18n.tr("access_cloud_drafts_from_others") :

                i18n.tr("pc_log_in_get_cloud_space_for_free")

            color: LVColor.Text_Tertiary

            font: LVFont.SubtitleRegular12

            anchors.horizontalCenter: loginBtn.horizontalCenter

            anchors.bottom: loginBtn.top

            anchors.bottomMargin: 16

            wrapMode: Text.WordWrap

            width: parent.width - 32

            horizontalAlignment: Text.AlignHCenter

        }



        VETextButton {

            id: loginBtn

            type: VECType.VETextButton_primary

            width: 108

            height: 28

            anchors {

                horizontalCenter: parent.horizontalCenter

                bottom: parent.bottom

            }

            title: i18n.tr("pc_click_sign")

            onClicked: {

                AccountQmlContext.login(LoginEntranceType.CloudSpace)

            }

        }

    }

}


