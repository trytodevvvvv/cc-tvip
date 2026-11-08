gimport QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FusionUI

import HomeScene

import MaterialPanel

import VECreator

import GeneralBizUI

import account_service



Item {

	id: root

	anchors.fill: parent

	visible: !AccountQmlContext.isLogin



    property string loginTipString

    property string loginBtnString: i18n.tr("sign_tt")

    property string loginAgreementString: "<p>" + (VECContext.copywritingABTest() ? i18n.tr(LVSystemInfo.isMobile ? "pc_new_audio_agreeement_pad" : "pc_new_audio_agreeement"):i18n.tr(LVSystemInfo.isMobile ? "pc_sign_in_to_agree_pad" : "pc_sign_in_to_agree")) + "<a style='color:#00c1cd' href = \"userProtocol\">" + i18n.tr("user_agree_ment") + "</a>" + i18n.tr("and") + "<a style='color:#00c1cd' href = \"privacypolicy\">" + i18n.tr("pc_privacy_policy") + "</p>"



    signal loginClicked()



	Item {

		id: mainItem

		anchors {

			horizontalCenter: parent.horizontalCenter

            verticalCenter: parent.verticalCenter

		}

		width: 416

        height: 381



		Image {

            id: loadingImage

            source: "qrc:/MaterialPanel/resource/Sound/popupImgTiktok.svg"

            anchors {

                top: parent.top

                topMargin: 99

                horizontalCenter: parent.horizontalCenter

            }

            cache: true

            asynchronous : true

            smooth: true

            width: 50

            height: 50

            sourceSize: Qt.size(width, height)

        }



        Text {

            id: loginTipsText

            anchors {

                top: loadingImage.bottom

                topMargin: 8

                horizontalCenter: parent.horizontalCenter

            }

            color: LVColor.Indigo0

            font: LVFont.ButtonRegular11

            text: root.loginTipString

            wrapMode: Text.Wrap

            Layout.maximumWidth: CAPCUT ? 192 : 140

        }



        VETextButton {

            id: abortLoadingBtn

            anchors {

                top:  loginTipsText.bottom

                topMargin: 16

                horizontalCenter: parent.horizontalCenter

            }

            type: VECType.VETextButton_primary

            width: 186

            height: 20

            title: root.loginBtnString

            visible: true

            onReleased: {

                root.loginClicked()

            }

        }



        Rectangle {

            anchors {

                top: abortLoadingBtn.bottom

                topMargin: 16

                horizontalCenter: parent.horizontalCenter

            }

            width: 186

            height: tipsText.implicitHeight + 16

            radius: 4

            color: LVColor.White0A

            Text {

                id: tipsText

                anchors {

                    top: parent.top

                    topMargin: 8

                    left: parent.left

                    leftMargin: 8

                }

                textFormat: Text.RichText

                color: LVColor.White00

                font: LVFont.ButtonRegular11

                wrapMode: Text.Wrap

                width: 170

                text: loginAgreementString

                onLinkActivated: {

                    if(link === "userProtocol") {

                        LVWindowManager.showWebDialog(i18n.tr("user_agree_ment"), HomePageViewModel.getUserAgreement())

                    }else if(link === "privacypolicy"){

                        LVWindowManager.showWebDialog(i18n.tr("privacy_pol_icy"), HomePageViewModel.getPrivacyAgreement())

                    }

                }

            }

        }

	}

}
