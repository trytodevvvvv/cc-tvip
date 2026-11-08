import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene

import MaterialPanel

import GeneralBizUI



import VECreator

import account_service



ScrollView {

    id: root

    property CloudMediaInspectorViewModel inspectorViewModel: null

    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff



    ColumnLayout {

        id: mainItem

        anchors.fill: parent

        width: 416

        spacing: 0



        Image {

            id: loadingImage

            Layout.topMargin: 12

            Layout.alignment: Qt.AlignHCenter

            Layout.preferredWidth: 50

            Layout.preferredHeight: 50

            source: "qrc:/MaterialPanel/resource/Sound/popupImgTiktok.svg"

            cache: true

            asynchronous : true

            smooth: true

            sourceSize: Qt.size(width, height)

        }



        Text {

            id: loginTipsText

            Layout.topMargin: 8

            Layout.alignment: Qt.AlignHCenter

            Layout.maximumWidth: CAPCUT ? 192 : 140

            text: i18n.tr("pc_cloud_sign_material")

            color: LVColor.Indigo0

            font: LVFont.ButtonRegular11

            wrapMode: Text.Wrap

        }



        LVButton {

            id: loginBtn

            Layout.topMargin: 16

            Layout.alignment: Qt.AlignHCenter

            Layout.preferredWidth: 186

            Layout.preferredHeight: 20

            text: i18n.tr("tt_sign_in")

            primary: true

            onClicked: {

                AccountQmlContext.login(LoginEntranceType.MaterialCloud)

            }

        }



        Rectangle{

            Layout.topMargin: 16

            Layout.alignment: Qt.AlignHCenter

            Layout.preferredWidth: 186

            Layout.preferredHeight: tipsText.implicitHeight + 18

            radius: 4

            color: LVColor.White0A

            Text {

                textFormat: Text.RichText

                id: tipsText

                text: "<p>" + (VECContext.copywritingABTest() ? i18n.tr(LVSystemInfo.isMobile ? "pc_new_audio_agreeement_pad" : "pc_new_audio_agreeement"):i18n.tr(LVSystemInfo.isMobile ? "pc_sign_in_to_agree_pad" : "pc_sign_in_to_agree")) + "<a style='color:#00c1cd' href = \"userProtocol\">" + i18n.tr("user_agree_ment") + "</a>" + i18n.tr("and") + "<a style='color:#00c1cd' href = \"privacypolicy\">" + (CAPCUT ? i18n.tr("pc_privacy_policy") : i18n.tr("pc_cn_privacy_policy")) + "</p>"

                color: LVColor.White00

                font: LVFont.ButtonRegular11

                anchors {

                    top: parent.top

                    topMargin: 8

                    left: parent.left

                    leftMargin: 8

                }

                wrapMode: Text.Wrap

                width: 170

                onLinkActivated: {

                    if(link === "userProtocol")

                    {

                        root.inspectorViewModel?.showWebDialog(i18n.tr("user_agree_ment"),HomePageViewModel.getUserAgreement())

                    }

                    if(link === "privacypolicy")

                    {

                        root.inspectorViewModel?.showWebDialog(i18n.tr("privacy_pol_icy"),HomePageViewModel.getPrivacyAgreement())

                    }

                }

            }

        }

        Item {

            Layout.fillHeight: true

        }

    }

}


