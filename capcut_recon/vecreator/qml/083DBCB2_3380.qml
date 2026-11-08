2import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import FusionUI

import GeneralBizUI

import MaterialPanel

import VipBiz



Item {

    id: root

    property var generateCountList: []

    property int generateCountIndex: 0

    signal generateCountSelected(int index)



    function trackVipShow() {

        const tracked = []

        for (let i = 0; i < generateCountList.length; ++i) {

            const identifier = generateCountList[i].benefit

            if (!!identifier && tracked.indexOf(identifier) < 0) {

                tracked.push(identifier)

                vip.trackVipFunctionDetails(identifier, "show")

            }

        }

    }



    function trackVipClick(index) {

        if (index < 0 || index >= generateCountList.length) {

            return

        }

        const identifier = generateCountList[index].benefit

        if (!!identifier) {

            vip.trackVipFunctionDetails(identifier, "click")

        }

    }



    height: title.height + background.height + background.anchors.topMargin

    anchors.left: parent.left

    anchors.right: parent.right

    Text{

        id: title

        height: 13

        verticalAlignment: Text.AlignVCenter

        font: LVFont.TextMedium10

        color: LVColor.Text_Tertiary

        text: i18n.tr("pc_ai_video_number_gen")

    }



    Rectangle {

        id: background

        height: 28

        anchors.top: title.bottom

        anchors.topMargin: 8

        anchors.left: parent.left

        anchors.right: parent.right

        color: Qt.rgba(255,255,255,0.04)

        radius: 8



        ListView {

            id: listView

            anchors.fill: parent

            anchors.margins: 2

            clip: true

            interactive: false

            orientation: ListView.Horizontal

            model: root.generateCountList

            spacing: 2

            delegate: Rectangle {

                property bool selected: root.generateCountIndex == index

                width: (background.width - listView.anchors.margins * 2 - (listView.count - 1) * listView.spacing) / Math.max(1, listView.count)

                height: background.height - listView.anchors.margins * 2

                color: selected ? Qt.rgba(255, 255, 255, 0.08) : LVColor.Clear

                radius: 4

                Text {

                    id: countText

                    text: modelData.text

                    color: LVColor.Text_Secondary

                    font: LVFont.TextMedium10

                    verticalAlignment: Text.AlignVCenter

                    horizontalAlignment: Text.AlignHCenter

                    anchors.centerIn: parent

                }

                VipFeatureIcon {

                    vipIdentifier: modelData.benefit

                    iconSizeType: VipFeatureIconType.IconSizeType_small

                    anchors.left: countText.right

                    anchors.bottom: countText.top

                    anchors.bottomMargin: -width / 2

                }

                MouseArea {

                    anchors.fill: parent

                    onClicked: {

                        root.trackVipClick(index)

                        root.generateCountSelected(index)

                    }

                }

            }

        }

    }

}


