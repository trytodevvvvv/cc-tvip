import QtQuick

import GeneralBiz

import VECreator



import FusionUI

import GeneralBizUI



Item {

    id:root

    Accessible.name: "EmptyCollectItemInfoView"

    property CommonOnlineResourceInfoViewModel baseViewModel: null

    

    Image {

        id: empty_image

        visible: baseViewModel.isShowEmptyCollectIcon

        source: "qrc:/FunctionPanel/resources/empty_collect.svg"

        width: 48

        height:48

        anchors{

            verticalCenter: parent.verticalCenter

            horizontalCenter: parent.horizontalCenter

        }

        sourceSize: Qt.size(width * 2, height * 2)

    }

    Text {

        id: tipLabel

        Accessible.description: "EmptyCollectItemInfoView"

        anchors{

            horizontalCenter: parent.horizontalCenter

            top: empty_image.visible ? empty_image.bottom : undefined

            topMargin: empty_image.visible ? 4 : undefined

            verticalCenter: empty_image.visible ? undefined : parent.verticalCenter

        }

        text: baseViewModel != null ? baseViewModel.title : ""

        //width: parent.width

        //height: parent.height

        color: {

            if(baseViewModel && baseViewModel.titleColor){

                return baseViewModel.titleColor

            }

            return LVColor.Text_Tertiary

        }

        font: baseViewModel != null ? baseViewModel.titleFont : LVFont.SubtitleRegular12

        horizontalAlignment: Text.AlignLeft

        elide: Text.ElideRight

        LVToolTip {

            anchors.fill: parent

            visible: tipLabel.truncated

            text: tipLabel.text

        }

    }

    width: baseViewModel.width

    height: baseViewModel.height

}


