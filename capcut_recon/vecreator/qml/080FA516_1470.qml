import QtQuick

import QtQuick.Controls

import FusionUI

import UserAccountCancellation

import VECreator



LVModalDialog {

    id: root

    deleteOnClose: true

    fixedHeight: 182

    fixedWidth: 376

    title: i18n.tr("pc_cancell_account")



    UserAccountCancellationRemindViewModel {

        id: viewModel

    }

    LVModalDialog.TitleBar {

        id: titleBar

    }

    Column {

        spacing: 4



        anchors {

            left: parent.left

            margins: 16

            right: parent.right

            top: titleBar.bottom

        }

        Text {

            color: LVColor.White0

            font: LVFont.Body13

            text: i18n.tr("pc_the_account_has_requested_to_be_cancelled")

        }

        Text {

            color: LVColor.Grey4

            font: LVFont.SubtitleRegular12

            text: i18n.tr("pc_account_deleting_and_can_interrupt")

            width: 344

            wrapMode: Text.Wrap

        }

    }

    Item {

        anchors.bottom: parent.bottom

        height: 54

        width: parent.width



        Rectangle {

            color: LVColor.White0A

            height: 1

            width: parent.width

        }

        LVButton {

            anchors.centerIn: parent

            primary: true

            text: i18n.tr("web_i_know")



            onClicked: {

                viewModel.burriedAction();

                close();

            }

        }

    }

}


