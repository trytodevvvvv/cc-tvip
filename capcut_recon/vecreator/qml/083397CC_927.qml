import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import PersonalPage

import FeedFlow

import GeneralBizUI

Item{

    id: root



    property OnlineDraftTemplateInfoViewModel item: null

    property bool isHoverClick: false

    property TemplateDetailControl control: null

    visible: feedItemDetail.visible



    FeedItemDetail {

        id: feedItemDetail

        anchors.fill: parent

    }



    Connections {

        target: control

        function onSigShowDetailPage(){

            feedItemDetail.updateItemDetail(item, isHoverClick)

            feedItemDetail.detailViewModel.clickToDetailPageBuriedPointUpload()

        }

        function onSigCloseDetailPage(){

            feedItemDetail.closeDetailPage()

        }

    }

}






