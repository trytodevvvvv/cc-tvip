import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel



import VECreator

import GeneralBizUI



LVWindow {

    id: root

    

    property VideoMouthShapeDriverToneViewModel baseViewModel

    property TextReadingCategoryInfoViewModel categoryViewModel: baseViewModel ? baseViewModel.category : null



    height: 380

    showCloseBtn: true

    showMaxBtn: false

    showMinBtn: false

    movable: false

    interceptClose: true

    color: LVColor.Clear

    flags: Qt.Window | Qt.Tool



    onCategoryViewModelChanged: {

        init()

    }



    //onActiveFocusItemChanged: {

    //    if (!activeFocusItem) {

    //        visible = false;

    //    }

    //}



    function init() {

        if(categoryViewModel) {

            categoryViewModel.getData()

            categoryViewModel.setSettingViewModel(baseViewModel)

        }

    }



    onAttemptClose: {

        root.hide();

    }



    Rectangle{

        anchors.fill: parent

        color: LVColor.Fill_Background_Level3

        LVWindow.TitleBar {

            id: titleBar

            height: 37

            color: LVColor.Fill_Background_Level4

            Text{

                id: chooseText

                x: 8

                height: parent.height

                verticalAlignment: Text.AlignVCenter

                anchors.centerIn: parent

                text: i18n.tr("pc_lipsync_title_voice")

                font: LVFont.ButtonSemibold11

                color: LVColor.Text_Primary

            }

        }



        TextReadingSettingView {

            baseViewModel: root.baseViewModel

            bottomBarVisible: false

            anchors.topMargin: titleBar.height

        }





        QUIButton{

            id: confirmBtn

            anchors.right: parent.right

            anchors.rightMargin: 7

            anchors.bottom: parent.bottom

            anchors.bottomMargin: 7

            width: 72

            height: 22

            radius: 4

            title: i18n.tr("pc_confirm")

            //textRightMargin: 12

            //textLeftMargin: 12

            textTopMargin: 3

            textBottomMargin: 3

            titleFont: LVFont.ButtonSemibold11

            color: "#505057"

            textDefaultColor: enabled ? LVColor.White0 : LVColor.Indigo0

            onClicked: {

                baseViewModel?.confirm();

                root.hide();

            }

        }

    }

}


