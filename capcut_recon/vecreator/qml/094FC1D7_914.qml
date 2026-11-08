import QtQuick

import GeneralBiz

import Qt5Compat.GraphicalEffects

import FusionUI

import HomeScene



import VECreator

import GeneralBizUI

Item {

    id: root

    property alias queryItems: webItem.queryItems

    property LynxVipCardViewModel viewModel: LynxVipCardViewModel{



    }



    readonly property bool loaded: webItem.state === LynxWebViewItem.StateReady



	function geometryChanged(){

        webItem.geometryChanged()

    }



    Rectangle {

        id: webviewContainer

        anchors.fill: parent

        color: LVColor.Clear



        LynxWebViewItem {

            id: webItem

            sourceUrl: "commerce_vas_home"

            anchors.fill: parent



            Component.onCompleted:{

                viewModel.setWebViewItem(webItem)

                //if (parent) {

                //    webItem.reload()

                //}

            }

        }

    }

}


