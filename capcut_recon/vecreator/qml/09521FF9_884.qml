simport QtQuick

import VECreator

import FusionUI

import HomeScene



HomePageCommonButton {

    property HomePageLocalDraftViewModel viewModel: null

    property string colorModeSvgProvider: "image://modecolor/"



    iconUrl: colorModeSvgProvider + "qrc:/HomeScene/resources/recycle_bin_icon.svg"

    text: i18n.tr("pc_trash_bin")

    onClicked: {

        console.log("click recycle bin button")

        viewModel.openRecycleBinWindow()

        recycleHint.visible = false

    }

    Rectangle {

        id: recycleHint

        visible: HomePageViewModel.showGoToTrashToast

        anchors {

            left: parent.right

            leftMargin: -width * 0.5

            bottom: parent.top

            bottomMargin: -width * 0.5

        }

        color: LVColor.Brand_Primary_Default

        width: 8

        height: 8

        radius: width * 0.5

    }

}


