import QtQuick

import Qt5Compat.GraphicalEffects

import GeneralBiz



import VECreator

import GeneralBizUI



import FusionUI

Item {

    id: root

    property CommonOnlineResourceInfoViewModel baseViewModel : ItemViewModel

    width: parent.width

    height: parent.height



    signal rightClicked()



    ResourceInfoView {

        id: resInfo

        baseViewModel: root.baseViewModel

        width: root.width

        height: root.height

        anchors {

            top: parent.top

            horizontalCenter: parent.horizontalCenter

        }



        Drag.supportedActions: Qt.CopyAction



        contentView: Item {

            anchors.fill: parent



            Image {

                id: image

                smooth: true

                asynchronous: true

                sourceSize: Qt.size(width, height)

                fillMode: Image.PreserveAspectFit

                source: "qrc:/FunctionPanel/resources/Video/null.png"

                anchors.fill: parent

            }

        }

    }



    VELazyLoader {

        id: textLoader

        active: baseViewModel != null ? baseViewModel.titleVisible : false

        anchors {

            top: resInfo.bottom

            topMargin: 4

            left: parent.left

            leftMargin: 4

        }



        Text {

            id: titleLabel



            visible: baseViewModel != null ? baseViewModel.titleVisible : false

            text: baseViewModel != null ? baseViewModel.title : ""

            height: baseViewModel != null ? baseViewModel.titleHeight : 18

            color: LVColor.Text_Tertiary

            font: LVFont.SubtitleRegular12

            wrapMode: Text.Wrap

            elide: Text.ElideRight

        }

    }

}


