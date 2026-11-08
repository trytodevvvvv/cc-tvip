import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import HomeScene

import VECreator



Rectangle {

    id: root

    z: 1000

    width: 712

    height: 60

    color: LVColor.Black1_BG_Level3

    radius: 8

    opacity: 0

    border.color: LVColor.Line_Level2

    border.width: 1

    layer.enabled: true

    layer.effect: DropShadow {

        color: LVColor.Transparency_Black_100

        horizontalOffset: 0

        verticalOffset: 0

        radius: 0

        spread: 1

    }



    property string enterFrom: ""

    property string mainTitle: i18n.tr("pc_cloud_auto_upload_banner_title")

                    .arg(`<font color="${LVColor.State_Warning_Default}">${CloudAutoBackupManager.settings.freeQuota}</font>`)

    property CloudAutoBackupNotifyBarViewModel viewModel: CloudAutoBackupNotifyBarViewModel {}

    property bool allDevicesEnable: false // Automatic backup of all devices

    property bool newDevicesEnable: false // Automatic backup of new devices is enabled



    signal beforeShow()

    signal beforeOpen()

    signal beforeCancel()

    signal closing()



    onVisibleChanged: {

        if(visible) {

            root.beforeShow()

            fadeInAnim.start()

        }

    }



    function close() {

        if (root.opacity == 1) {

            fadeOutAnim.start()

        }

    }



    MouseArea {

        anchors.fill: parent

    }



    RowLayout {

        anchors.fill: parent

        anchors.margins: 16

        spacing: 16



        VETextWithTip {

            Layout.fillWidth: true

            elide: Text.ElideRight

            font: LVFont.H6Headline14

            color: LVColor.White0_Text_Primary

            text: root.mainTitle

        }

        Item {

            Layout.fillWidth: true

            Layout.preferredHeight: 28

        }

        LVButton {

            Layout.preferredHeight: 28

            Layout.preferredWidth: 80

            primary: true

            text: i18n.tr("pc_cloud_auto_upload_banner_button")

            onClicked: {

                root.beforeOpen()

                VEUtils.backupUtils.showSettingDialogConfig({

                    allDevicesEnable: root.allDevicesEnable,

                    newDevicesEnable: root.newDevicesEnable,

                    enterFrom: root.enterFrom,

                }, root.Window.window)

            }

        }

        QUIButton {

            activedIconSource: "qrc:/FunctionPanel/resources/close.svg"

            defaultColor: LVColor.Fill_TransParency_Block

            defaultIconSource: "qrc:/FunctionPanel/resources/close.svg"



            iconHeight: 18

            iconWidth: 18

            iconSourceSize: Qt.size(width, height)

            radius: width / 2

            onClicked: {

                root.beforeCancel()

                const dialogCom = Qt.createComponent("qrc:/FusionUI/src/window/LVInfoDialog.qml");

                if (dialogCom.status === Component.Ready) {

                    const dialog = dialogCom.createObject(root, {

                        mainText: i18n.tr("pc_cloud_auto_upload_banner_cancel_title"),

                        subText: i18n.tr("pc_cloud_auto_upload_banner_cancel_text"),

                        confirmBtnText: i18n.tr("confirm"),

                        cancelBtnText: i18n.tr("cancel"),

                    });

                    if (dialog) {

                        dialog.confirmBtnClicked.connect(function() {

                            root.closing()

                            root.close()

                        });

                        dialog.transientParent = root.Window.window;

                        dialog.showInCenterOf(root.Window.window);

                    }

                }

            }

        }

    }



    NumberAnimation {

        id: fadeOutAnim

        properties: "opacity"

        target: root

        from: 1

        to: 0

        duration: 250

        onStopped: {

            root.visible = false

        }

    }



    NumberAnimation {

        id: fadeInAnim

        properties: "opacity"

        target: root

        from: 0

        to: 1

        duration: 250

    }



    Component.onCompleted: {

        fadeInAnim.start()

    }

}


