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



import account_service

import VipBiz



Item {

    id: root

    property int count: listView.count



    onVisibleChanged: {

        viewModel.endPreview();

    }



    function checkEndPreview(globalPos){

        for(var i = 0; i < listView.contentItem.children.length; i++){

            var item = listView.contentItem.children[i]

            var pos = item.mapFromGlobal(globalPos)

            var listPos = listView.mapFromGlobal(globalPos)

            

            if(item.contains(pos) && listPos.y > 0 && listPos.y < listView.height){

                return;

            }

        }

        viewModel.endPreview();

    }



    Connections{

        target: viewModel

        function onIsPreviewingChanged(){

            if(!viewModel.isPreviewing){

                listView.index = -1;

            }

        }

        function onSigTaskSuccess(){

            return;

            if(visible && !viewModel.isPreviewing){

                var item = listView.contentItem.children[0]

                item.onClick()

                listView.index = 0

            }

        }

    }

    Text {

        id: generateHistoryTitle

        text: i18n.tr("pc_int_sound_effect_maintitle")

        font: LVFont.ButtonSemibold11

        color: LVColor.Text_Primary

    }



    Text {

        id: progressText

        text: viewModel.progressInfo

        font: LVFont.ButtonSemibold11

        color: LVColor.Grey1

        property bool isTooLong: (contentWidth + generateHistoryTitle.contentWidth + 14) > parent.width

        anchors.rightMargin: 12

        anchors.right: parent.right

        anchors.top: isTooLong ? generateHistoryTitle.bottom : parent.top

        anchors.topMargin: isTooLong ? 6 : 0

    }



    VEListView{

        id: listView

        anchors.top: progressText.bottom

        anchors.topMargin: 8

        anchors.bottom: parent.bottom

        anchors.left: parent.left

        anchors.right: parent.right

        property int index: -1

        model: viewModel.generateHistory

        clip: true

        cacheBuffer: listView.height * 2

        

        spacing: 12

        delegate: AISoundHistoryItem{

            id: item

            selected: listView.index === model.index

            MouseArea{

                anchors.fill: parent

                propagateComposedEvents: true

                onClicked: {

                    if(!item.loading && !item.isError) {

                        var ret = item.onClick()

                        if(ret){

                            listView.index = model.index

                            vip.trackVipFunctionDetails(vip.ai_sound, "click")

                        }

                        mouse.accepted = false

                    }

                    if(item.isError && item.canRetry){

                        viewModel.retry(model.index)

                    }

                }

            }

        }

        onModelChanged: {

            viewModel.endPreview();

        }

    }

}


