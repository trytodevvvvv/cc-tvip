import QtQuick

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import FusionUI

import HomeScene



import VECreator

import GeneralBiz

import PopupWndMgr

Rectangle {

    id: root



    // Show priority

    // 1. Blue text label(only visible when isSubTab is false)

    // viewModel.transText Cloud space update text prompt, disappear after clicking

    // 2. Blue digital label (99+ display over 99)

    // root.transCount Cloud space transmission digital prompt, it will not disappear after clicking

    // root.transText activity page updates the number prompt, disappears after clicking

    // 3. Small blue dots

    // newNotifyVisible New feature reminder for personal templates/team templates, which will only be displayed when the label is not displayed.

    // The group cloud space will also display when there are new files

    // 4. Team Version VIP Logo

    property string transText: ""

    property HomePageTabViewModel viewModel: null

    property int transCount: viewModel?.transCount ?? 0

    property bool newNotifyVisible: viewModel?.newNotifyVisible ?? false

    property bool isSubTab: false

    property string iconSource: viewModel?.defaultIcon ?? ""

    property string title: viewModel?.title ?? ""

    property color titleColor: viewModel !== null ?(viewModel.selected ? LVColor.Text_Primary  : LVColor.Text_Secondary) : LVColor.Text_Tertiary

    property alias iconVisible: iconItem.visible

    property alias teamVipIconVisible: teamVipIcon.visible

    property alias containsMouse: mouseArea.containsMouse

    property real iconLeftMargin: 14

    property real titleLeftMargin: 10

    property var rightItem: undefined

    width: 164

    height: 42

    radius: 8

    color: viewModel?.selected ? LVColor.HomePage_Tabe_Background : LVColor.Clear



    signal clicked()



    RowLayout {

        id: rowLayout

        anchors.fill: parent

        spacing: 0



        property Item midItem: Item {

            Layout.fillWidth: true

            Layout.fillHeight: true

        }



        Item {

            id: iconItem

            Layout.preferredHeight: 18

            Layout.preferredWidth: 18

            Layout.leftMargin: root.iconLeftMargin

            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

            Image {

                id: iconImage

                anchors.fill: parent

                sourceSize: Qt.size(18,18)

                source: root.iconSource

                asynchronous: true

            }

            ColorOverlay {

                anchors.fill: iconImage

                color: viewModel?.selected || LVColor.Color_Mode === 0  ?  LVColor.Clear : LVColor.Tab_Icon_Background

                source: iconImage

            }

        }

        VETextWithTip {

            id: titleLabel

            Accessible.name: text

            Accessible.description: text

            text: root.title

            color: root.titleColor

            font: LVFont.SubtitleSemibold12

            textFormat: Text.PlainText

            elide: Text.ElideRight

            maximumLineCount: 1

            Layout.fillWidth: true

            Layout.maximumWidth: implicitWidth + 4

            Layout.leftMargin: root.titleLeftMargin

            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

        }

        QUIButton {

            id: transmissionCount

            objectName: "transmissionBtn"

            visible: title.length > 0

            Layout.leftMargin: 8

            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

            Layout.preferredHeight: 14

            Layout.minimumWidth: 14

            radius: 36

            antialiasing: true

            defaultColor: LVColor.Main_Solid_Default

            title: {

                if (viewModel) {

                    if (viewModel.transText.length > 0 && !root.isSubTab) return viewModel.transText;

                }

                if (root.transCount > 0) {

                    return root.transCount < 100 ? root.transCount : "99+"

                }

                return root.transText;

            }

            onTitleChanged: {

                Layout.preferredWidth = LVFont.getTextRect(titleFont, title).width + 8;

            }

            titleFont: LVFont.OverlineRegular10

            imageAsynchronous:true

        }

        Rectangle {

            visible: root.newNotifyVisible

            Layout.preferredHeight: 6

            Layout.preferredWidth: 6

            Layout.leftMargin: 4

            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

            radius: width / 2

            color: LVColor.Main_Solid_Default

        }

        Image {

            id: teamVipIcon

            visible: false

            height: 16

            width: 45

            Layout.leftMargin: 4

            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

            sourceSize: Qt.size(width, height)

            source: "qrc:/HomeScene/resources/vipTeamIconNew.svg"

        }

        Component.onCompleted: {

            let extraItems = [midItem, rightItem];

            for (let extraItem of extraItems) {

                if (extraItem) {

                    extraItem.parent = rowLayout;

                }

            }

            console.log("--------------------------------source", root.iconSource);

        }

    }

    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true

        

        onClicked: {

            root.clicked()

            viewModel?.tabClicked()

        }

    }

}


