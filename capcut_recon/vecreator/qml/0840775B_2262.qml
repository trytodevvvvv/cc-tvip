import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import VECreator

import GeneralBizUI





LVWindow {

    id: root



    property var viewModel: null



    fixedHeight: 195

    fixedWidth: 356

    

    modality: Qt.ApplicationModal

    movable: true

    resizable: false

    showMinBtn: false

    enableFixMacBackgroundColor: true

    title: i18n.tr("delete_forever")



    property real loginButtonHeight: 48



    Component.onCompleted: {

        if (content.height > 0) {

            root.fixedHeight = content.height

        }

    }



    LVWindow.TitleBar {

        id: titleBar

    }



    Item {

        id: content

        anchors.left: parent.left

        anchors.leftMargin: 24

        anchors.rightMargin: 24

        anchors.top: titleBar.bottom

        width: parent.width - 24 * 2

        height: parent.height



        Text {

            id: title

            text: i18n.tr("verification_pc")

            height: 22

            font: LVFont.H5Headline16

            color: LVColor.White0

            horizontalAlignment: Text.AlignHCenter

            anchors.horizontalCenter: parent.horizontalCenter

            anchors.top: parent.top

            anchors.topMargin: 24

        }



        Text {

            id: subtitle

            text: i18n.tr("third_description_pc")

            height: 18

            font: LVFont.SubtitleRegular12

            color: LVColor.Text_Placeholder

            horizontalAlignment: Text.AlignHCenter

            anchors.horizontalCenter: parent.horizontalCenter

            anchors.top: title.bottom

            anchors.topMargin: 6

        }



        LoginPlatformButton {

            property var info: viewModel.authorizeInfo()

            id: authorizeBtn

            height: root.loginButtonHeight

            width: parent.width

            title: info.title

            logo: info.iconUrl

            normalColor: LVColor.White1A

            borderWidth: 0

            onClicked: viewModel.thirdPartyLogin(info.platform)

            anchors.top: subtitle.bottom

            anchors.topMargin: 16

        }

    }

}


