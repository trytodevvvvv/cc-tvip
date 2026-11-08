import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

import GeneralBizUI

import account_service

import VipBiz

Rectangle {

    id: root

    implicitWidth: rowLayout.implicitWidth

    implicitHeight: (CAPCUT && isSmall) ? 13 : 16

    color: LVColor.Clear



    property bool isSmall: true

    property bool isSubscribed: true

    property bool isExpire: false

    property var icon: {

        if (!CAPCUT) {

            return vip.IconTeamsSmall;

        }

        if (root.isSmall) {

            if (root.isSubscribed) {

                return vip.IconTeamsSmallSubscribedIcon;

            } else {

                return vip.IconTeamsSmallNormalIcon;

            }

        } else {

            if (root.isExpire) {

                return vip.IconTeamsExpiredIcon;

            } else {

                return vip.IconTeamsIcon;

            }

        }

    }



    Rectangle {

        visible: CAPCUT

        anchors.fill: parent

        radius: 4

        color: LVColor.Black0_BG_Level2

        border.width: isSmall ? 0.5 : 0

        border.color: LVColor.Alpha10W_White_01

    }



    RowLayout {

        id: rowLayout

        anchors.fill: parent

        spacing: 0



        Image {

            Layout.preferredWidth: icon.size.width

            Layout.preferredHeight: icon.size.height

            sourceSize: icon.sourceSize

            source: icon.source

            Layout.leftMargin: CAPCUT ? 3 : 0

            Layout.alignment: Qt.AlignVCenter

        }

        Text {

            visible: CAPCUT

            font: root.isSmall ? LVFont.QualityModel8 : LVFont.SubtitleSemibold10

            color: LVColor.Text_Primary

            text: i18n.tr("pc_m10n_teams")

            Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft

            Layout.leftMargin: isSmall ? 1 : 2

            Layout.rightMargin: 4

        }

    }

}
