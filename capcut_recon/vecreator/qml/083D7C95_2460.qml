import FusionUI

import MaterialPanel

import QtQuick

import FunctionPanel

import QtQuick.Layouts

import GeneralBizUI



ColumnLayout {

    id: loadingPage



    // character

    property string mainText: ""   // xx% in process

    property string subText: ""



    // picture

    property alias loadingBacgroundImage: loadingBgImage.source

    property alias loadingImage: loadingAnimatedImage.source



    // Cancel

    signal cancelClicked()



    width: parent.width



    Image {

        id: loadingBgImage

        Layout.preferredWidth: 92

        Layout.preferredHeight: 92

        Layout.alignment: Qt.AlignHCenter

        source: "qrc:/FunctionPanel/resources/Text/AICloneTone/LoadingBg.svg"



        AnimatedImage {

            id: loadingAnimatedImage

            anchors.centerIn: parent

            asynchronous: AbTestConfigSettings.enableAnimatedImageAsync

            width: 44

            height: 44

            source: "qrc:/MaterialPanel/resource/Text/loading_animation.webp"

        }

    }



    Text {

        id: main_text_item

        Layout.fillWidth: true

        Layout.preferredHeight: 24

        Layout.topMargin: -15

        Layout.bottomMargin: 12



        text: mainText



        verticalAlignment: Text.AlignVCenter

        horizontalAlignment: Text.AlignHCenter

        elide: Text.ElideRight

        font: LVFont.H6Headline14

        color: LVColor.Text_Inverted

    }



    Item {

        id: sub_text_container

        Layout.fillWidth: true

        Layout.preferredHeight: sub_text_item.contentHeight

        Layout.topMargin: -15

        Layout.bottomMargin: 12

        implicitHeight: sub_text_item.implicitHeight

        visible: subText.length > 0



        Text {

            id: sub_text_item

            text: subText

            visible: subText.length > 0



            width: 290

            anchors.centerIn: parent

            verticalAlignment: Text.AlignVCenter

            horizontalAlignment: Text.AlignHCenter

            font: LVFont.SubtitleSemibold11

            color: LVColor.Text_Tertiary

            wrapMode: Text.WordWrap

        }

    }



    LVButton {

        id: btn_cancel

        Layout.preferredWidth: 72

        Layout.preferredHeight: 24

        Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom



        text: i18n.tr("cancel")



        onClicked: {

            loadingPage.cancelClicked()

        }

    }

}
