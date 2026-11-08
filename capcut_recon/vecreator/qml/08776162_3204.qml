import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import VECreator



import HomeScene

import account_service

import GeneralBizUI

Item {

    id: root



    property int panelType : LoginEntranceType.Other

    property string loginBtnText : i18n.tr("sign_pc")

    property string loginTipsText : ""

    property string loginPrivacyTips : "<p>" + i18n.tr("pc_brand_sign_agree")

                                        .arg("<a style='color:#00c1cd' href = \"userProtocol\">" + i18n.tr("user_agree_ment") + "</a>")

                                        .arg("<a style='color:#00c1cd' href = \"privacypolicy\">" + (CAPCUT ? i18n.tr("pc_privacy_policy") : i18n.tr("pc_cn_privacy_policy")) + "</a>")

                                        + "</p>"



    width: Math.max(250, Math.min(308, parent.width))

    height: logo.height + loginBtn.anchors.topMargin + loginBtn.height + loginTips.anchors.topMargin +

            loginTips.implicitHeight + privacyTips.anchors.topMargin + privacyTips.implicitHeight

    visible: !AccountQmlContext.isLogin

    anchors {

        horizontalCenter: parent.horizontalCenter

        verticalCenter: parent.verticalCenter

    }



    Image {

        id: logo

        width: 72

        height: 50

        source: "qrc:/MaterialPanel/resource/Base/loginPageLogo.svg"

        sourceSize: Qt.size(width * 2, height * 2)

        anchors {

            top: parent.top

            horizontalCenter: parent.horizontalCenter

        }

    }



    VETextButton {

        id: loginBtn

        width: 220

        height: 40

        anchors {

            top: logo.bottom

            topMargin: 24

            horizontalCenter: parent.horizontalCenter

        }

        title: root.loginBtnText

        //type: VECType.VETextButton_secondary1

        defaultColor: LVColor.Black5

        hoveredColor: LVColor.Fill_Button_Level4

        activedColor: LVColor.Black2

        titleFont: LVFont.SubtitleSemibold12

        onReleased: {

            AccountQmlContext.login(panelType)

        }

    }



    Text {

        id: loginTips

        width: parent.width

        color: LVColor.Grey1A

        font: LVFont.ButtonRegular11

        text: root.loginTipsText

        wrapMode: Text.Wrap

        horizontalAlignment: Text.AlignHCenter

        anchors {

            top: loginBtn.bottom

            topMargin: 8

            horizontalCenter: parent.horizontalCenter

        }

    }



    Text {

        id: privacyTips

        textFormat: Text.RichText

        width: parent.width - 24

        color: LVColor.Text_Secondary

        font: LVFont.ButtonRegular11 

        wrapMode: Text.WrapAnywhere

        text: root.loginPrivacyTips

        anchors {

            top: loginTips.bottom

            topMargin: 24

            horizontalCenter: parent.horizontalCenter

        }

        onLinkActivated: {

            if(link === "userProtocol")

            {

                HomePageViewModel.showUserAgreement()

            }

            if(link === "privacypolicy")

            {

                HomePageViewModel.showPrivacyAgreement()

            }

        }

    }





}


