import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import VECreator

import GeneralBiz

import GeneralBizUI





import FusionUI

import MaterialPanel

import SceneManager

import DigitalHuman

Item {

    id: root

    property AiModelCategoryViewModel categoryViewModel: null

    property bool isTrendingLoading: categoryViewModel.isTrendingLoading

    property real itemRowSpacing: 28

    property real itemColSpacing: 16

    

    Component.onCompleted: {

        init()

    }

    function init() {

        if (categoryViewModel) {

            categoryViewModel.getData()

        }

    }

    

    ListModel {

        id: categoryModel

    }

    // Tab Components

    CanDropExpandCategoryViewEx {

        id: categoryTabContainer

        anchors.top: parent.top

        width: parent.width

        height: 24

        needColor: true

        categoryDataModel: categoryModel

        categoryModelControl: categoryViewModel

        popWinCloseAfterClick: true

        needScollToStart: false

        topMargin: 0

        bottomMargin: 0

        onClickedIndex:(index, categoryInfo)=>{

            console.log("catagory select index:" + index + ",categoryId:" + categoryInfo.categoryId + ",categoryName:" + categoryInfo.categoryName)

            root.categoryViewModel.refreshDataByCategory(categoryInfo.categoryId)

        }



        onCurrentSelectIndexChanged:{

            

        }



        onShowTab:(index, categoryInfo)=>{

            root.categoryViewModel.showCategoryTab(categoryInfo.categoryId)

        }

    }

    

    Text {

        id: titleTips

        font: LVFont.ButtonRegular11

        color: LVColor.Text_Placeholder

        width: parent.width

        visible: !viewModel.enableOpt

        text: i18n.tr("pc_clothvideo_desc_pose")

        anchors.top: categoryTabContainer.bottom

        anchors.topMargin: 12

        wrapMode: Text.WordWrap

    }

    

    //
