import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

Item {

    id: root

    property EnterpriseJoinViewModel viewModel: null

    property string enterpriseName: viewModel ? viewModel.joinedEnterpriseName : ""

    height: layout.height + 40

    ColumnLayout {

        id: layout

        spacing: 0

        anchors {

            top: parent.top

            topMargin: 24

            left: parent.left

            leftMargin: 16

            right: parent.right

            rightMargin: 16

        }

        Text {

            Layout.fillWidth: true

            text: i18n.tr("pc_corporation_joined").arg(enterpriseName)

            font: LVFont.SubtitleSemibold12

            color: LVColor.White00

            wrapMode: Text.Wrap

        }



        Text {

            Layout.fillWidth: true

            Layout.topMargin: 4

            text: i18n.tr("pc_corporation_change")

            font: LVFont.ButtonRegular11

            color: LVColor.Grey2

            wrapMode: Text.Wrap

        }



        Image {

            Layout.preferredWidth: 279

            Layout.preferredHeight: 225

            Layout.alignment: Qt.AlignHCenter

            sourceSize: Qt.size(279 * 3, 225 * 3)

            source: "qrc:/HomeScene/resources/enterprise_introduce.webp"

        }



        LVButton {

            text: i18n.tr("pc_corporation_go")

            Layout.preferredHeight: 24

            Layout.preferredWidth: implicitWidth

            Layout.alignment: Qt.AlignRight

            primary: true

            onClicked: {

                viewModel?.enterJoinedEnterprise()

            }

        }

    }

}


