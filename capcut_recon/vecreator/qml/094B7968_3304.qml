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

    

    property HomePageTabViewModel viewModel: null

    property string transText: ""



    height: 50

    width: 164



    color: LVColor.Clear



    onParentChanged: {

        if (root.parent) {

            root.width = Qt.binding(function () { return parent.width })

        }

    }



    HomePageTabItem {

        width: root.width

        viewModel: root.viewModel

        transText: root.transText

        onClicked: {

            if (viewModel === null) {

                return

            }

            if(viewModel.tabType() === HomePageTabViewModel.Campaign ||

               viewModel.tabType() === HomePageTabViewModel.LynxCampaign) {

                transText = ""

            }

            if (viewModel.tabType() == HomePageTabViewModel.EnterpriseManagement) {

                viewModel.transCount = 0

            }

            if (viewModel.tabType() == HomePageTabViewModel.Cloud) {

                viewModel.transText = ""

            }

        }

    }



    Connections {

        target: viewModel

        function onFirstLoadInfos(tagCount) {

            if(viewModel.tabType() === HomePageTabViewModel.Campaign ||

               viewModel.tabType() === HomePageTabViewModel.LynxCampaign)

                transText = tagCount;

        }

    }



    UseGuideNew {

        id: autoBackupUseGuide

        transientParent: root.Window.window

        bubbleType: PopupWinMgrDefine.UserBubbleAutoBackupSuccess

        text: i18n.tr("pc_cloud_auto_upload_first_open_toast")

        direction: "right"

        visible: guideLoaderActive

        hasVideo: false

        deltaYOffset: 18

        enableAutoClose: true

        enableCloseBtn: false

        width:176+12

        z: 320

        parent: root

        guideLoaderActive: {

            let ret =  root.viewModel?.tabType() === HomePageTabViewModel.Cloud &&

                HomePageViewModel.showAutoBackupGuide

                root.visible &&

                root.Window.window &&

                root.Window.window.visible &&

                (root.Window.window.visibility != Window.Minimized);

            return ret;

        }

        guideLoaderVisible: guideLoaderActive



        onNotifyViewed:{

            timer.stop()

        }



        function closeWindow() {

            if (autoBackupUseGuide.visible) {

                autoBackupUseGuide.closeUseGuidePanel()

            }

        }

        

        function moveWindow() {

            if(guideLoaderActive){

                autoBackupUseGuide.showWindow()

            }

        }

        

        function showWindow() {

            x = root.mapToGlobal(0, 0).x + root.width

            y = root.mapToGlobal(0, 0).y + (root.height / 2) - (autoBackupUseGuide.height / 2);

            if(guideLoaderActive){

                autoBackupUseGuide.showUseGuidePanel(x, y)

            }

        }

    }



    Timer{

        id: timer

        running: autoBackupUseGuide.visible

        repeat: true

        interval: 33

        onTriggered: autoBackupUseGuide.showWindow()

    }

}


